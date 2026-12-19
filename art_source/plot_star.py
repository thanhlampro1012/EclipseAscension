"""Plot the Y coordinates in star_motion.gd's 60 Hz motion trace."""
import ast
import csv
import sys
from pathlib import Path

source = Path(sys.argv[1])
with source.open(encoding="utf-8-sig") as handle:
    trace = list(csv.DictReader(handle))
assert [int(r["tick"]) for r in trace] == list(range(1, 1441))

svg = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1080 648" role="img">',
       '<title>Tinh Vũ · Độ cao mũi giày và đầu kiếm theo tick</title>',
       '<rect width="1080" height="648" fill="#101927"/>',
       '<g font-family="Segoe UI, sans-serif" fill="#e5f3ff" font-size="15">',
       '<text x="42" y="44" font-size="24" font-weight="bold">TINH VŨ   /   Chuyển động trong trận</text>',
       '<text x="42" y="73" fill="#a8bfd4">Độ cao theo mét   ·   60 tick/giây   ·   Kiếm Đơn   ·   seed 2088</text>']


def panel(top, start, end, title, marks, series):
    def x(tick):
        return 90 + (tick - start) * 935 / (end - start)
    svg.append(f'<text x="42" y="{top}" font-weight="bold" font-size="17">{title}</text>')
    data = {key:[ast.literal_eval(row[key])[1] for row in trace[start-1:end]] for key,_,_ in series}
    ceiling = round(max(map(max, data.values()))*1.1, 2)
    bottom = min(0, round(min(map(min, data.values()))*1.1, 2))
    def y(value):
        return top + 190 - 148*(value-bottom)/(ceiling-bottom)
    for step in range(5):
        h = bottom + step*(ceiling-bottom)/4
        svg.append(f'<path d="M90 {y(h)}H1025" stroke="#2e425a"/>')
        svg.append(f'<text x="74" y="{y(h)+5}" text-anchor="end" fill="#a8bfd4">{h:.2f}</text>')
    for tick, label in marks:
        svg.append(f'<path d="M{x(tick)} {top+35}v155" stroke="#6e869f" stroke-dasharray="4 4"/>')
        svg.append(f'<text x="{x(tick)}" y="{top+215}" text-anchor="middle">{label} · {tick}</text>')
    for i,(key,label,color) in enumerate(series):
        path = " ".join(f"{x(start+j):.1f},{y(h):.2f}" for j,h in enumerate(data[key]))
        svg.append(f'<polyline points="{path}" stroke="{color}" fill="none" stroke-width="2.8" stroke-linejoin="round"/>')
        svg.append(f'<text x="{678+190*i}" y="{top}" fill="{color}">●  {label}</text>')


panel(120,1,65,"01   /   Mũi giày Warden",[(1,"D"),(17,"A"),(34,"W"),(58,"Dừng")],
      [("left_toe","Trái","#75d9ff"),("right_toe","Phải","#f9c783")])
panel(387,81,150,"02   /   Đầu kiếm",[(88,"Lấy đà"),(104,"Phản"),(113,"Phản kích"),(139,"Lướt")],
      [("tip","Warden","#75d9ff"),("boss_tip","Kỵ Sĩ","#f9c783")])
svg.append('</g></svg>')
Path(sys.argv[2]).write_text("\n".join(svg)+"\n", encoding="utf-8")
