"""Start an isolated MySQL 8 server for the runtime tests."""
from contextlib import contextmanager
import os
from pathlib import Path
import re
import secrets
import shutil
import socket
import subprocess
import time
import tempfile

SQL = Path(__file__).resolve().parents[1]


class Lab:
    def __init__(self, folder, binaries):
        self.folder = folder
        self.bin = binaries.resolve()
        self.env = dict(os.environ, MYSQL_TEST_LOGIN_FILE=str(folder / "unused"))
        self.env.pop("MYSQL_PWD", None)
        with socket.socket() as sock:
            sock.bind(("127.0.0.1", 0))
            self.port = sock.getsockname()[1]

    def password(self, user):
        password = secrets.token_hex(24)
        path = self.folder / (user + ".cnf")
        path.write_text(f"[client]\npassword={password}\n", encoding="ascii")
        return password

    def connect(self, user="root"):
        return [str(self.bin / "mysql"), f"--defaults-file={self.folder / (user + '.cnf')}",
                "--protocol=TCP", "--host=127.0.0.1", f"--port={self.port}", f"--user={user}",
                "--ssl-mode=REQUIRED", "--skip-reconnect", "--local-infile=0", "--connect-timeout=3",
                "--batch", "--raw", "--skip-column-names", "--default-character-set=utf8mb4"]

    def query(self, sql, user="root", error=None):
        result = subprocess.run(self.connect(user), env=self.env, capture_output=True,
                                input=("SET time_zone='+00:00';\n" + sql + "\n").encode(), timeout=40)
        diagnostic = result.stderr.decode(errors="replace")
        if error is not None:
            if result.returncode and re.search(rf"^ERROR {error} \(", diagnostic, re.M):
                return
            raise RuntimeError(f"{user}: expected MySQL error {error}, got {diagnostic or 'success'}")
        if result.returncode:
            raise RuntimeError(f"{user}: {diagnostic[:350]}")
        return result.stdout.decode().strip()

    def install(self):
        security = SQL / "07_Security"
        files = [SQL / "01_Database/001_create_database.sql"]
        for directory in ("02_Tables", "04_Stored_Procedures"):
            files.extend(sorted((SQL / directory).glob("*.sql")))
        for prefix in ("010", "020", "030", "040", "065", "075"):
            file, = security.glob(prefix + "_*.sql")
            files.append(file)
        files.extend(sorted((SQL / "05_Triggers").glob("*.sql")))
        files.append(SQL / "10_Testing/runtime_fixture.sql")
        for file in files:
            prefix = "" if file == files[0] else "USE voltgrid;\n"
            self.query(prefix + file.read_text(encoding="utf-8-sig"))


@contextmanager
def isolated_server(binaries):
    # Use the current user's private temp area, outside the checkout.
    folder = Path(tempfile.gettempdir()).resolve() / ("voltgrid-" + secrets.token_hex(12))
    if os.name == "nt":
        folder.mkdir()  # Inherit the Windows user temp directory ACL.
    else:
        folder.mkdir(mode=0o700)
    process = None
    ready = False
    try:
        db = Lab(folder, binaries)
        data = folder / "data"
        data.mkdir()
        command = [str(db.bin / "mysqld"), "--no-defaults", f"--basedir={db.bin.parent}",
                   f"--datadir={data}", "--console"]
        subprocess.run(command + ["--initialize-insecure", "--skip-networking"],
                       check=True, timeout=120, env=db.env, capture_output=True)
        startup = folder / "startup.sql"
        startup.write_text("ALTER USER 'root'@'localhost' IDENTIFIED BY '"
                           + db.password("root") + "';\n", encoding="ascii")
        process = subprocess.Popen(command + [f"--port={db.port}", "--bind-address=127.0.0.1",
                                   "--mysqlx=OFF", "--skip-log-bin", "--secure-file-priv=NULL",
                                   f"--init-file={startup}"], env=db.env, stdout=subprocess.DEVNULL)
        deadline = time.monotonic() + 45
        while process.poll() is None and time.monotonic() < deadline:
            try:
                port, location = db.query("SELECT @@port, @@datadir;").split("\t")
            except RuntimeError:
                time.sleep(0.2)
                continue
            if int(port) != db.port or not data.samefile(location):
                raise RuntimeError("Wrong server identity")
            ready = True
            startup.unlink()
            yield db
            return
        raise RuntimeError("Private MySQL server did not start")
    finally:
        try:
            if process and process.poll() is None:
                try:
                    if ready:
                        db.query("SHUTDOWN;")
                        process.wait(timeout=20)
                finally:
                    if process.poll() is None:
                        process.kill()
                        process.wait(timeout=10)
        finally:
            shutil.rmtree(folder)
