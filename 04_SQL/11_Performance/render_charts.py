"""Render publication PNGs directly from the captured benchmark CSV files."""

import csv
import os
from pathlib import Path
import math

from PIL import Image, ImageDraw, ImageFont

ROOT=Path(__file__).resolve().parents[2]
RESULTS = Path(os.environ.get("VOLTGRID_RESULTS", ROOT / "07_Performance_Results"))
CHARTS=RESULTS/"charts"
INK="#172b40"
MUTED="#4a6376"
GRID="#d3dce4"
BLUE="#15618f"
GREEN="#187b5c"
ORANGE="#be541c"


def rows(path):
    with path.open(newline="",encoding="utf-8") as stream:
        return list(csv.DictReader(stream))


def font(size):
    try:
        return ImageFont.truetype("segoeui.ttf",size)
    except OSError:
        return ImageFont.load_default(size)


def chart(title,subtitle,height):
    image=Image.new("RGB",(1420,height),"#fdfefe")
    draw=ImageDraw.Draw(image)
    draw.text((58,42),title,fill=INK,font=font(42))
    draw.text((60,104),subtitle,fill=MUTED,font=font(23))
    return image,draw


def baseline(tier):
    path=RESULTS/"baseline"/tier/"summary.csv"
    if not path.exists():
        return
    data=sorted(rows(path),key=lambda row:row["workload"])
    im,draw=chart(f"VoltGrid baseline latency | {tier} sessions",
                  "Median and interquartile range across 30 measurements per workload",840)
    xmin,xmax=290,1290
    lo,hi=0.1,1000.0

    def x(value):
        frac=math.log10(max(value,lo)/lo)/math.log10(hi/lo)
        return xmin+frac*(xmax-xmin)
    for tick in (.1,.3,1,3,10,30,100,300,1000):
        pos=x(tick)
        draw.line((pos,184,pos,710),fill=GRID,width=2)
        draw.text((pos,720),f"{tick:g}",anchor="mt",fill=MUTED,font=font(20))
    for i,r in enumerate(data):
        y=196+i*51
        draw.text((111,y+13),r["workload"],anchor="lm",fill=INK,font=font(24))
        for kind,color,dy in (("server",BLUE,0),("client",ORANGE,17)):
            med=float(r[f"{kind}_median_ms"])
            q1,q3=(float(r[f"{kind}_q{q}_ms"]) for q in (1,3))
            draw.line((x(q1),y+dy,x(q3),y+dy),fill=color,width=4)
            draw.ellipse((x(med)-6,y+dy-6,x(med)+6,y+dy+6),fill=color)
    draw.text(((xmin+xmax)/2,770),"Latency in milliseconds (log scale)",anchor="mt",fill=INK,font=font(23))
    for pos,color,label in ((813,BLUE,"Server statement"),(1060,ORANGE,"Client observed")):
        draw.ellipse((pos,148,pos+14,162),fill=color)
        draw.text((pos+22,140),label,fill=INK,font=font(21))
    im.save(CHARTS/(f"baseline_{tier}.png"),dpi=(160,160))


def optimization(tier):
    data=[]
    for path in sorted((RESULTS/"optimization"/tier).glob("*/summary.csv")):
        if path.parent.name.endswith("-write-probe"):
            continue
        grouped={}
        for row in rows(path):
            grouped.setdefault((row["comparison"],row["workload"]),{})[row["variant"]]=row
        for (test,work),pair in sorted(grouped.items()):
            b=float(pair["control"]["server_median_ms"])
            c=float(pair["candidate"]["server_median_ms"])
            if b>0:
                data.append((test,work,100*(b-c)/b))
    if not data:
        return
    data.sort()
    height=290+len(data)*54
    im,draw=chart(f"VoltGrid optimization comparisons | {tier} sessions",
                  "Percentage change in paired median server latency. Positive values indicate faster execution.",height)
    left,right,top=320,1235,160
    low=10*min(-1,math.floor(min(v for _,_,v in data)/10))
    high=10*max(1,math.ceil(max(v for _,_,v in data)/10))
    def x(point):
        return left+(point-low)*(right-left)/(high-low)
    for point in range(math.ceil(low/50)*50,high+1,50):
        position=x(point)
        draw.line((position,top,position,height-91),fill=INK if point==0 else GRID,width=2)
        draw.text((position,height-75),f"{point:g}%",anchor="mt",font=font(19),fill=MUTED)
    for i,(test,work,pct) in enumerate(data):
        y=top+12+i*54
        draw.text((71,y+17),f"{test} / {work}",anchor="lm",fill=INK,font=font(24))
        start,end=sorted((x(0),x(pct)))
        draw.rectangle((start,y,end,y+32),fill=GREEN if pct>=0 else ORANGE)
        label=f"{pct:+.2f}%" if abs(pct)<0.1 else f"{pct:+.1f}%"
        draw.text((1280,y+16),label,anchor="lm",fill=INK,font=font(22))
    im.save(CHARTS/f"optimization_{tier}.png",dpi=(160,160))


if __name__=="__main__":
    CHARTS.mkdir(exist_ok=True)
    for tier in ("10k","50k","100k"):
        baseline(tier)
        optimization(tier)
