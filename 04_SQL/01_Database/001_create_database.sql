-- Execute only after Phase 5.2 approval and a clear, privileged preflight.
-- An existing schema causes an error. Stop on that error.
CREATE DATABASE `voltgrid`
    DEFAULT CHARACTER SET = utf8mb4
    DEFAULT COLLATE = utf8mb4_0900_ai_ci;
