"""Render cross-tier VoltGrid charts from the accepted native benchmark CSVs."""

import math

from render_charts import RESULTS, CHARTS, INK, MUTED, GRID, BLUE, GREEN, ORANGE, chart, font, rows

TIERS = ("10k", "50k", "100k")
LABELS = {
    "W01": "Port timeline", "W02": "Regional quarter volume", "W03": "Station reservations",
    "W04": "July energy", "W05": "Daily meter evidence", "W06": "Regional issued revenue",
    "W07": "Payment reconciliation", "W08": "Uncaptured charges", "W09": "Customer history",
    "W10": "Fault and maintenance",
}
FOCUS = (
    ("I01", "W05", "Single-column time index"),
    ("R03", "W10", "Fault and maintenance rewrite"),
    ("I05", "W06", "Issued-revenue covering index"),
    ("I06", "W07", "Payment-reconciliation covering index"),
)
TIER_COLORS = ("#775394", "#157f87", "#b75630")


def panel(draw, x, y, width, height, label):
    draw.rounded_rectangle((x, y, x + width, y + height), radius=12, fill="#f6f9fb", outline=GRID, width=2)
    draw.text((x + 20, y + 13), label, fill=INK, font=font(23))


def marker(draw, x, y, color, size=5):
    draw.ellipse((x-size, y-size, x+size, y+size), fill=color)


def ms(value):
    return f"{value:.3f}" if value < 10 else f"{value:.2f}"


def scalability():
    data = {tier: {r["workload"]: r for r in rows(RESULTS/"baseline"/tier/"summary.csv")} for tier in TIERS}
    image, draw = chart("VoltGrid physical dataset scalability",
                        "Median server latency in ms. Whiskers show IQR. Each workload has its own logarithmic scale.", 1415)
    for i, (label, title) in enumerate(LABELS.items()):
        left, top = 58+(i%2)*659, 152+(i//2)*244
        width, height = 644, 224
        panel(draw, left, top, width, height, f"{label}  {title}")
        stats = [[float(data[tier][label][f"server_{stat}_ms"]) for stat in ("q1","median","q3")] for tier in TIERS]
        bottom = min(s[0] for s in stats)*0.80
        ceiling = max(s[2] for s in stats)*1.40
        def y(value):
            return top+164-105*math.log(value/bottom)/math.log(ceiling/bottom)
        points=[]
        for j, (tier,(q1,med,q3)) in enumerate(zip(TIERS,stats,strict=True)):
            x=left+113+j*206
            draw.line((x,top+60,x,top+170),fill=GRID,width=1)
            draw.line((x,y(q3),x,y(q1)),fill=BLUE,width=3)
            for edge in (q1,q3):
                draw.line((x-6,y(edge),x+6,y(edge)),fill=BLUE,width=2)
            draw.text((x,top+187),tier,anchor="mt",fill=MUTED,font=font(20))
            points.append((x,y(med),med))
        draw.line([(x,pos) for x,pos,_ in points],fill=BLUE,width=2)
        for x,pos,val in points:
            marker(draw,x,pos,BLUE)
            draw.text((x+12,pos-7),ms(val),anchor="lb",fill=INK,font=font(19))
    image.save(CHARTS/"scalability.png",dpi=(160,160))


def focus():
    data={}
    for tier in TIERS:
        for r in rows(RESULTS/"optimization"/tier/"comparisons.csv"):
            data[tier,r["comparison"],r["workload"]]=r
    image,draw=chart("VoltGrid baseline versus optimized latency",
                     "Paired median server time by physical tier. The horizontal axes are logarithmic.",1000)
    for x,color,tag in [(920,BLUE,"Baseline"),(1080,GREEN,"Candidate faster"),(1280,ORANGE,"Slower")]:
        marker(draw,x,148,color)
        draw.text((x+12,137),tag,fill=INK,font=font(18))
    for i,(label,work,title) in enumerate(FOCUS):
        left,top=58+(i%2)*659,185+(i//2)*387
        panel(draw,left,top,644,362,f"{label} / {work}  {title}")
        values=[(tier,*(float(data[tier,label,work][key]) for key in
                     ("server_control_ms","server_candidate_ms","median_improvement_pct"))) for tier in TIERS]
        low=10**math.floor(math.log10(min(min(a,b) for _,a,b,_ in values)))
        high=10**math.ceil(math.log10(max(max(a,b) for _,a,b,_ in values)))
        if high<=low:
            high=low*10
        def x(value):
            return left+100+430*math.log(value/low)/math.log(high/low)
        for power in range(round(math.log10(low)),round(math.log10(high))+1):
            tick=10**power
            loc=x(tick)
            draw.line((loc,top+72,loc,top+292),fill=GRID,width=2)
            draw.text((loc,top+304),f"{tick:g}",anchor="mt",fill=MUTED,font=font(19))
        for j,(tier,control,candidate,pct) in enumerate(values):
            y=top+105+j*70
            color=GREEN if pct>=0 else ORANGE
            draw.text((left+20,y-13),tier,fill=INK,font=font(20))
            a,b=x(control),x(candidate)
            draw.line((a,y-7,b,y+7),fill=MUTED,width=2)
            marker(draw,a,y-7,BLUE)
            marker(draw,b,y+7,color)
            draw.text((left+625,y+1),f"{pct:+.1f}%",anchor="rm",fill=color,font=font(20))
        draw.text((left+318,top+336),"Median server latency (ms)",anchor="mt",fill=MUTED,font=font(18))
    image.save(CHARTS/"cross_tier_optimization.png",dpi=(160,160))


def storage():
    data = rows(RESULTS/"index_storage_comparison.csv")
    groups = {}
    for row in data:
        groups.setdefault(row["index_id"], {})[row["tier"]] = float(row["change_mib"])
    highest = max(v for group in groups.values() for v in group.values())
    ceiling=math.ceil(highest)
    image,draw=chart("VoltGrid optional index allocation",
                     "Estimated increase in secondary-index allocation after InnoDB statistics refresh.",840)
    left,right=277,1280
    def x(value):
        return left+(right-left)*value/ceiling
    for tick in range(ceiling+1):
        pos=x(tick)
        draw.line((pos,173,pos,665),fill=GRID,width=2)
        draw.text((pos,683),str(tick),anchor="mt",fill=MUTED,font=font(21))
    for i,(label, group) in enumerate(sorted(groups.items())):
        y=201+i*65
        draw.text((79,y+18),label,anchor="lm",fill=INK,font=font(25))
        for j,tier in enumerate(TIERS):
            bar=y+j*13
            draw.rectangle((left,bar,x(group[tier]),bar+10),fill=TIER_COLORS[j])
    for j,(tier,color) in enumerate(zip(TIERS,TIER_COLORS,strict=True)):
        pos=875+j*118
        draw.rectangle((pos,144,pos+14,158),fill=color)
        draw.text((pos+21,139),tier,fill=INK,font=font(19))
    draw.text(((left+right)/2,740),"Approximate additional allocation (MiB)",anchor="mt",fill=INK,font=font(24))
    image.save(CHARTS/"index_allocation_by_tier.png",dpi=(160,160))


if __name__ == "__main__":
    CHARTS.mkdir(exist_ok=True)
    scalability()
    focus()
    storage()
