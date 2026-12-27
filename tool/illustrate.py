"""Originais do SpiderClicker. Execute com Python 3 a partir da raiz do projeto."""
from math import sin, cos, pi
from pathlib import Path
from random import Random
from xml.etree.ElementTree import fromstring

ink, grey, silver, paper, white, none = '#191919', '#696969', '#BDBDBD', '#EEEEEE', '#FFFFFF', 'none'

def write(folder, i, shape, width=128, height=None):
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {width} {height or width}" stroke-linejoin="round" stroke-linecap="round">\n{shape}</svg>\n'
    fromstring(svg)
    path = Path('assets', folder, str(i)+'.svg')
    path.parent.mkdir(exist_ok=True, parents=True)
    path.write_text(svg)

def group(shape, transform='', opacity=1):
    a = f' transform="{transform}"' if transform else ''
    b = f' opacity="{opacity}"' if opacity != 1 else ''
    return f'<g{a}{b}>\n{shape}</g>\n'

def style(fill, stroke, w):
    return f'fill="{fill}"' + (f' stroke="{stroke}" stroke-width="{w}"' if stroke != none else '')

def path(d, fill=none, stroke=ink, w=1.5):
    return f'<path d="{d}" {style(fill, stroke, w)}/>\n'

def el(x,y,r,ry=None,fill=none,stroke=ink,w=1.5):
    return f'<ellipse cx="{x:g}" cy="{y:g}" rx="{r:g}" ry="{(ry or r):g}" {style(fill, stroke, w)}/>\n'

def dot(x,y,r=1,c=ink):
    return el(x,y,r,None,c,none)

def rect(x,y,w,h,r=0,fill=none,stroke=ink,sw=1.5):
    return f'<rect x="{x:g}" y="{y:g}" width="{w:g}" height="{h:g}" rx="{r:g}" {style(fill,stroke,sw)}/>\n'

def star(x,y,s=1,c=ink):
    return group(path('M0 -6 Q1 -1 5 0 Q1 1 0 6 Q-1 1 -5 0 Q-1 -1 0 -6Z',c,none),f'translate({x} {y}) scale({s})')

def mirror(left,x=64):
    return left + group(left, f'translate({2*x} 0) scale(-1 1)')

def radial(shape, x,y,n):
    return ''.join(group(shape, f'rotate({360*i/n:g} {x} {y})') for i in range(n))

def points(x,y,r,n,offset=-.5):
    return [(x+r*cos((offset+2*i/n)*pi), y+r*sin((offset+2*i/n)*pi)) for i in range(n)]

def poly(pts,*style):
    return path('M'+' '.join(f'{x:.2f} {y:.2f}' for x,y in pts)+'Z', *style)

# Adornos centrados no abdômen e no rosto assimétrico da aranha Noto.
hat = [
    el(68,29,29,5,ink,white,1) + path('M50 7 Q65 3 86 7 L83 28 Q70 33 53 28Z',ink,white,1)+el(68,7,18,3,grey,ink,1)+path('M52 22 Q67 27 84 22 L83 28 Q67 33 53 28Z',paper) + path('M55 12 L56 19',none,grey,2),
    path('M47 12 L58 19 L68 5 L77 19 L89 12 L84 29 Q68 33 52 29Z',paper)+path('M52 25 Q68 28 84 25 L84 30 Q68 34 52 30Z',grey)+star(68,19,1)+''.join(el(x,y,2,2,white) for x,y in [(47,11),(68,5),(89,11)]),
    dot(69,9,3)+path('M44 29 Q48 8 69 10 Q88 10 91 32Z',paper)+path('M47 26 Q35 27 30 34 Q46 37 73 30Z',ink,white,1)+path('M69 10 Q57 13 55 26 M69 10 Q79 14 79 30',none,grey,1)+star(66,21,.85),
    path('M36 33 Q47 29 52 25 L67 3 Q68 1 89 9 L74 11 L85 25 L100 31 Q77 43 36 33Z',ink,white,1)+path('M51 25 Q67 30 85 25 L89 30 Q67 35 47 29Z',white)+rect(60,26,11,7,1,silver)+rect(63,28,5,3,0,ink,none)+star(67,17,.8,paper),
    group(dot(61,72,30,white),opacity=.13)+el(61,72,30,29,none,ink,5)+el(61,72,30,29,none,white,2.5)+path('M41 58 Q48 49 58 49',none,white,3)+rect(39,92,44,8,4,white)+rect(45,94,12,4,2,grey,none)+dot(75,96,1.7)+mirror(rect(27,67,6,14,2,silver),61)
]
face = [
    path('M38 69 Q50 67 60 71 Q71 69 83 74 L81 77 C79 91 63 88 62 78 Q60 74 58 77 C54 87 39 85 40 73Z',ink,white,1)+path('M44 77 L49 72 M49 79 L54 73 M67 80 L72 75 M72 82 L77 76',none,grey,2),
    path('M38 70 L42 72 M58 76 Q60 74 62 76 M78 76 L83 74',none,ink,2.2)+el(50,74,8,8,none,ink,2.4)+el(70,77,8,8,none,ink,2.4)+path('M44 73 L47 70 M64 76 L67 73',none,white,1.3),
    path('M39 75 C39 42 84 42 84 75',none,ink,5)+path('M39 75 C39 42 84 42 84 75',none,white,1.2)+mirror(rect(34,66,9,18,4,ink,white,1)+rect(32,70,5,10,2,grey),61.5),
    path('M35 61 L60 69 L87 65 Q82 84 70 84 Q64 84 60 87 Q57 82 48 82 Q39 82 35 61Z',ink,white,1)+path('M42 70 Q51 70 56 76 Q47 82 42 70 M79 74 Q70 72 64 78 Q73 84 79 74',paper,none),
    path('M77 79 Q90 83 86 96 Q83 104 80 107',none,ink,2)+el(70,76,9,9,none,ink,4)+el(70,76,9,9,none,white,1.5)+path('M65 73 L68 70',none,white,1.3)+dot(80,107,2)
]
neck = [
    path('M58 98 L64 98 L67 116 L61 122 L55 116Z',ink,white,1)+path('M55 93 Q61 91 67 93 L64 100 H58Z',grey)+path('M58 110 L64 105 M57 115 L65 109',none,white,2),
    mirror(path('M62 98 C55 96 45 86 44 95 C41 110 47 111 62 101Z',ink,white,1)+path('M56 99 L50 98 M55 101 L51 103',none,grey,1),61)+rect(57,95,8,9,3,paper),
    path('M66 98 Q79 106 90 107 L87 117 Q76 115 64 102Z',grey)+path('M53 99 L61 99 L60 121 H51Z',ink,white,1)+path('M53 107 H60 M53 114 H60 M77 104 L73 110 M84 106 L81 114',none,white,2)+rect(43,91,37,10,5,paper)+path('M48 97 L60 97 M71 95 L76 95',none,grey,1),
    ''.join(el(61+19*cos(pi*i/10),89+11*sin(pi*i/10),3,3,white,ink,1) for i in range(11))+el(61,107,4,5,paper),
    path('M42 88 L61 104 L80 88',none,white,2)+el(61,105,9,9,white)+dot(61,105,7)+star(61,105,1,white)
]
wings = [
    path('M46 54 C39 36 25 30 12 34 Q17 49 26 49 L22 53 Q35 62 46 54Z',white)+path('M23 41 L38 51 M26 49 L32 52',none,grey,1),
    path('M44 53 C20 45 3 19 14 13 Q30 8 44 53Z M44 53 C12 35 19 69 44 53Z',paper)+path('M18 20 L37 45 M27 52 L34 53',none,grey,1)+star(32,17,.65),
    path('M45 55 Q27 15 4 26 Q19 36 14 48 Q30 44 30 57 Q34 52 45 55Z',ink,white,1)+path('M15 46 Q21 25 45 55 Q28 33 30 55',none,silver,1),
    path('M46 56 L32 18 L12 8 L10 31Z M43 56 L16 44 L9 51 L24 62Z',white)+path('M12 8 L27 34 L46 56 M10 31 L27 34 L32 18 M16 44 L24 62',silver,grey,1),
    path('M45 50 Q24 39 14 9 Q5 17 15 34 Q9 30 5 25 Q2 38 17 46 L10 45 Q23 62 45 54Z',white)+path('M16 34 L29 46 M17 46 L26 50',none,grey,1.4)+star(31,22,1.4)+star(40,31,.7)
]
orbit = [
    el(68,7,24,5,none,ink,3.5)+el(68,7,24,5,none,white,1.5),
    ''.join(star(x,y,s) for x,y,s in [(11,25,.9),(30,8,.6),(104,28,1.5),(118,14,.7),(11,113,1.4),(101,118,.8)]),
    group(el(65,58,67,19,none,grey,1)+el(65,58,72,22,none,silver,.8), 'rotate(-46 65 58)')+el(115,7,5,5,paper)+dot(19,108,5)+star(103,28,.8),
    dot(12,37,5)+dot(116,37,5)+mirror(path('M29 13 A6 6 0 1 0 29 25 A7 7 0 0 1 29 13Z',paper),64)+el(64,6,5,5,white),
    mirror(group(radial(path('M16 7 V3',none,grey,1),16,16,12))+dot(16,16,9)+path('M10 11 Q19 3 24 15',none,white,1.6)+star(26,30,.75))+star(64,117,1.4)
]
emblem = [
    radial(el(67,40,2.4,4,white,ink,.9),67,45,6)+dot(67,45,2.8),
    path('M67 52 Q52 42 61 38 Q65 37 67 41 Q70 36 74 39 Q80 43 67 52Z',paper),
    path('M57 42 L61 38 H73 L77 42 L67 53Z',white)+path('M58 42 H76 M65 39 L63 42 L67 52 L71 42 L69 39',none,grey,1),
    path('M68 36 A9 9 0 1 0 76 48 Q64 49 68 36Z',white)+star(74,41,.8,white),
    path('M54 45 Q67 31 80 45 Q67 59 54 45Z',white)+dot(67,45,5)+star(67,45,.65,white)+path('M60 38 L58 35 M67 36 V33 M74 38 L76 35')
]
for i,shape in enumerate(hat+face+neck+[mirror(w,65) for w in wings]+orbit+emblem):
    write('wear',i,shape)

# Insetos. Geometria bilateral e identificação pela silhueta.
def insect(left,body):
    return mirror(left,32)+body

antenna = path('M29 23 Q26 12 20 10',none,ink,2)+dot(20,10,2)
legs = path('M30 27 L19 23 L14 15 M30 33 L17 33 L11 38 M28 38 L21 42 L17 49',none,ink,2.3)
wing = path('M31 29 C13 21 3 39 9 46 C18 56 27 40 31 29Z',paper)+path('M25 31 Q16 34 12 42',none,grey,1.3)
stripe = path('M24 35 H40 M25 40 H39 M27 45 H37',none,silver,2)
eye = el(25,21,5,6,grey)+dot(24,19,1.7,white)
fly = mirror(legs,32)+el(32,35,9,15,ink)+stripe+dot(32,22,9)+mirror(wing+eye,32)+el(32,29,4,6,ink)
skeeter = insect(path('M32 27 L17 18 L10 23 M31 32 L14 32 L9 44 M30 35 L18 44 L14 56',none,ink,2)+path('M32 30 C7 45 3 11 32 25Z',white)+path('M18 25 L27 27',none,grey,1)+dot(27,19,3),path('M32 7 V23',none,ink,2)+el(32,31,4,14,ink)+dot(32,18,5)+el(32,44,3,12,grey)+path('M30 40 H34 M30 46 H34 M30 51 H34',none,paper,2))
mothwing=path('M31 23 Q9 27 4 47 Q14 47 18 52 L30 47Z',silver)+path('M31 24 Q4 13 4 41 Q14 40 30 47Z',paper)+path('M8 34 Q20 34 29 42 M17 22 L29 34',none,grey,1.5)+dot(15,29,3)+dot(14,28,1,white)
moth=insect(mothwing+antenna,el(32,36,4,15,ink)+dot(32,24,5))
beetle=insect(legs+antenna,dot(32,19,8)+el(32,35,15,19,ink)+mirror(path('M31 29 Q9 20 17 44 Q21 55 31 55Z',grey)+path('M20 31 Q17 35 21 42',none,paper,2)+dot(25,34,3)+dot(23,44,2),32))
butter=insect(antenna+path('M31 35 C2 25 7 64 24 53 Q31 47 31 35Z',silver)+path('M32 30 C11 9 -1 6 6 29 Q9 45 32 37Z',ink)+path('M27 32 Q11 14 11 22 Q10 33 27 32Z',paper,none)+dot(21,45,4)+dot(21,45,2,white)+dot(13,35,1.5,white)+dot(18,36,1,white),el(32,36,3,14,ink)+dot(32,24,4))
luna=insect(antenna+path('M32 32 Q6 22 16 57 L23 48 Q35 46 32 32Z',silver)+path('M32 24 C23 23 9 9 2 25 Q6 25 9 35 Q14 42 31 39Z',white,ink,2)+path('M8 23 Q21 24 28 32 M14 35 L26 37 M20 45 L26 42',none,grey,1)+dot(17,30,4)+star(17,30,.55,white),el(32,34,4,14,grey)+dot(32,24,5)+path('M30 34 H34 M30 39 H34',none,white,1.7)+star(43,8,1.2)+star(55,46,1.3))
for i, shape in enumerate([fly,skeeter,moth,beetle,butter,luna]):
    write('bug',i,shape,64)

# Emblemas da oficina. Unidade 64; contorno 2,5; linhas de luz 1,5.
def u(d,fill=paper):
    return path(d,fill,ink,2.5)

def line(d,c=ink,w=2.5):
    return path(d,none,c,w)

def ring(x=32,y=32,r=16,c=paper):
    return el(x,y,r,r,c,ink,2.5)

def facet(x,y,r,n=8,c=paper):
    return poly(points(x,y,r,n),c,ink,2.5)

def stretch(shape,scale=.8,x=32,y=32):
    return group(shape,f'translate({x} {y}) scale({scale}) translate(-32 -32)')

def web(n=8):
    mesh=''
    for i in range(n):
        a,b=[points(32,32,25,n)[j%n] for j in (i,i+1)]
        c=points(32,32,16,n, -.5+1/n)[i]
        mesh+=line(f'M32 32 L{a[0]:.2f} {a[1]:.2f} Q{c[0]:.2f} {c[1]:.2f} {b[0]:.2f} {b[1]:.2f}')
    return mesh+stretch(mesh,.55)

bolt = u('M36 6 L12 36 H28 L25 58 L52 26 H36 L43 6Z',ink)+line('M34 17 L24 30 H31',silver,2)
diamond = u('M7 25 L18 12 H46 L57 25 L32 54Z')+line('M7 25 H57 M26 13 L21 25 L32 54 L43 25 L38 13')+u('M21 25 L32 54 L43 25Z',silver)
drop = u('M32 6 C29 18 13 26 13 38 A19 19 0 0 0 51 38 C51 26 35 18 32 6Z',silver)+line('M22 42 Q18 36 26 28',white,4)
moon = u('M38 8 A25 25 0 1 0 56 41 Q23 43 38 8Z',paper)+star(48,20,1.8)+star(37,28,.8)
spiral = line('M32 32 C32 24 45 28 41 37 C36 50 13 42 20 25 C26 10 54 14 53 35 C52 55 19 63 10 39 C4 21 19 6 36 7',ink,3.6)
orb=group(el(32,32,30,10,none,ink,2.5),'rotate(-35 32 32)')
planet = ring(32,32,17,silver)+line('M23 25 L29 21',white,3)+orb+dot(54,12,4)
spider=mirror(line('M26 29 L14 15 L8 20 M26 32 L12 27 L6 33 M26 36 L11 38 L8 46 M26 40 L17 48 L19 55'),32)+el(32,24,11,14,silver,ink,2.5)+ring(32,39,10,ink)+dot(29,40,1.8,white)+dot(35,40,1.8,white)+star(32,23,1,white)
bundle=el(32,32,18,25,paper,ink,2.5)+line('M17 19 Q25 27 50 32 M14 33 Q32 31 47 18 M18 48 Q36 32 50 32 M16 40 Q23 33 35 32 M23 53 Q35 42 48 41 M23 10 Q33 18 47 19',ink,2)
crown=u('M8 19 L21 29 L32 11 L43 29 L56 19 L50 47 Q32 53 14 47Z')+dot(8,18,4)+dot(32,11,4)+dot(56,18,4)+star(32,33,1.45)+line('M14 42 Q32 47 50 42')
paw=u('M9 44 L20 17 L50 7 L55 16 L27 29 L16 54 L8 55Z',silver)+ring(24,23,7,white)+dot(24,23,3)+line('M35 19 L47 14',white,2)
fang=u('M12 13 Q24 7 36 13 Q31 28 41 49 Q18 40 12 13Z',white)+line('M17 18 Q21 29 25 32',silver,2)
doublefang=mirror(u('M8 13 Q18 8 28 13 Q24 26 28 48 Q12 39 8 13Z',white)+line('M13 18 L17 28',silver,2),32)
gear=radial(rect(29,6,6,12,1,ink),32,32,8)+ring(32,32,19,silver)+ring(32,32,8,white)
eyeIcon=u('M6 32 Q32 -2 58 32 Q32 66 6 32Z')+ring(32,32,11,ink)+star(32,32,1.4,white)
target=ring(32,32,21)+ring(32,32,13,white)+dot(32,32,5)+radial(line('M32 6 V18'),32,32,4)
finger=u('M21 37 V16 Q25 10 30 16 V29 Q36 24 39 30 Q46 27 48 33 Q54 31 54 38 V46 L46 56 H25 L9 37 Q12 30 21 37Z',paper)+line('M30 29 V35 M39 30 V37 M48 33 V39')
grip=mirror(u('M28 8 Q-2 24 18 45 L29 35 Q18 30 28 8Z',silver)+line('M17 21 Q12 30 17 35',white,2),32)+ring(32,43,9)+dot(32,43,4)+line('M32 52 V58',ink,5)
venom=u('M22 11 H42 V17 H38 V23 A18 18 0 1 1 26 23 V17 H22Z',white)+path('M16 36 Q22 31 32 35 Q41 39 48 34 A16.4 16.4 0 1 1 16 36Z',grey,none)+dot(35,30,2)+dot(24,40,2,white)+star(36,44,1.3,white)
lab=u('M22 7 H42 V14 H38 V25 L54 49 Q57 55 50 55 H14 Q7 55 10 49 L26 25 V14 H22Z',white)+u('M20 35 Q24 32 32 35 Q40 38 44 35 L54 49 Q57 55 50 55 H14 Q7 55 10 49Z',silver)+dot(32,24,2)+dot(28,44,3,white)+dot(42,49,2)
factory=u('M8 54 L11 11 H19 L21 34 L37 22 V34 L54 22 V54Z')+line('M11 19 H20 M18 43 H23 M30 43 H35 M42 43 H47',ink,4)+star(34,13,1.25)
hearth=u('M7 33 L32 9 L57 33 H51 V54 H13 V33Z')+stretch(spider,.6,32,36)
nest=mirror(line('M9 25 L32 42 M6 35 L26 50',ink,3),32)+el(32,39,24,14,silver,ink,2.5)+el(32,33,23,10,white,ink,2.5)+line('M11 41 L25 47 M40 47 L52 41')+stretch(bundle,.46,23,27)+stretch(bundle,.51,41,24)
wheat=mirror(path('M29 50 Q9 48 10 27 Q27 27 29 50Z',silver,ink,2.5)+line('M20 37 L32 54'),32)+line('M31 55 V33')+stretch(fly,.63,32,20)
infinite=line('M32 32 C18 6 5 17 5 32 C5 47 18 58 32 32 C46 6 59 17 59 32 C59 47 46 58 32 32',ink,7)+star(32,11,1.15)+star(32,53,1.15)
magnet=u('M12 10 H26 V34 Q32 47 38 34 V10 H52 V36 A20 20 0 0 1 12 36Z',silver)+line('M12 22 H26 M38 22 H52')+star(32,8,1.35)
timer=ring(32,35,21)+rect(26,6,12,5,1,ink)+line('M32 11 V15 M46 20 L51 15 M32 22 V35 L42 39',ink,3.5)+dot(32,35,4)
leaf=radial(path('M32 32 Q12 17 22 10 Q27 7 32 13 Q37 7 42 10 Q52 17 32 32Z',silver,ink,2),32,32,4)+star(32,32,1.7)
renew=line('M12 31 A20 20 0 0 1 48 20 M52 33 A20 20 0 0 1 16 44',ink,4)+u('M39 23 L49 12 L53 26Z M25 41 L15 52 L11 38Z',ink)+line('M24 32 H40 M32 24 V40',ink,4)
thread=mirror(line('M18 10 Q44 26 32 33 Q17 44 35 54',grey,4),32)+line('M32 8 C16 22 50 42 32 56',ink,4)
garden=line('M32 56 V27 M32 50 L46 37 M32 48 L20 39')+mirror(u('M28 45 Q7 47 7 31 Q25 28 28 45Z',silver),32)+radial(el(32,14,5,8,paper,ink,2),32,21,6)+dot(32,21,5)
tower=u('M17 56 L22 28 L14 21 V10 H22 V16 H28 V10 H36 V16 H42 V10 H50 V21 L42 28 L47 56Z')+line('M22 28 H42 M18 51 H46 M32 36 V42',ink,3)
sat=rect(5,23,15,19,1,paper,ink,2.5)+rect(44,23,15,19,1,paper,ink,2.5)+line('M5 32 H59 M12 23 V42 M52 23 V42')+rect(23,16,18,32,3,silver,ink,2.5)+line('M32 18 V9 M27 42 H37')+dot(32,9,3)+dot(32,29,4,white)
nebula=u('M14 46 A10 10 0 0 1 13 26 A13 13 0 0 1 36 20 A12 12 0 0 1 54 32 A9 9 0 0 1 50 48Z',silver)+star(23,30,1.6,white)+star(44,38,1.1)+star(41,10,.95)+star(28,51,1.6)
portal=el(32,32,19,26,silver,ink,2.5)+el(32,32,13,20,ink)+star(32,30,1.85,white)+star(26,41,.55,white)+star(51,14,1.5)
constellation=line('M10 35 L22 15 L48 12 L40 32 L52 50 L24 46 L10 35 L40 32 L22 15',grey,2)+''.join(ring(x,y,4,white) for x,y in [(10,35),(22,15),(48,12),(40,32),(52,50),(24,46)])+star(20,33,1.4)
factoryMoon=stretch(factory,.79,29,37)+stretch(moon,.5,43,17)
spool=group(rect(17,14,30,36,1,silver,ink,2.5)+rect(11,8,42,9,4,white,ink,2.5)+rect(11,47,42,9,4,white,ink,2.5)+line('M17 26 L47 19 M17 34 L47 27 M17 42 L47 35 M30 47 L47 43',ink,2),'rotate(23 32 32)')
net=group(u('M12 28 L32 47 Q56 52 48 25Z')+el(32,21,22,12,silver,ink,2.5)+line('M15 15 L40 31 M24 10 L49 27 M15 28 L39 10 M24 31 L48 15 M32 47 V58'),'rotate(26 32 32)')
upgrades = [
    paw,doublefang,stretch(bolt,.88,37,32)+line('M8 23 H17 M4 32 H12 M9 41 H18'),spool,target,eyeIcon,
    finger+line('M10 13 Q14 5 22 5 M32 5 Q38 7 40 14'),stretch(finger,.85,32,35)+star(42,15,1.7)+star(12,23,1),
    spider,web()+stretch(gear,.56),bundle+star(47,16,1.5),
    ''.join(stretch(spider,.55,x,y) for x,y in [(32,17),(16,43),(48,43)]),nest,wheat,factory,lab,crown,infinite,
    magnet,net,stretch(timer,.8,29,34)+stretch(bolt,.56,44,22),stretch(bundle,.78,22,27)+stretch(bundle,.78,41,37),timer,renew,leaf,
    grip,thread,stretch(fang,.9,27,35)+stretch(moon,.67,42,21),venom,doublefang+star(32,46,1.65),spool+stretch(gear,.47,46,45),
    stretch(paw,.9,26,35)+stretch(diamond,.44,45,41),planet,moon,infinite+stretch(infinite,.48,32,32),
    hearth,stretch(drop,.73,32,24)+u('M10 38 Q32 52 54 38 L46 54 H18Z',silver),garden,spool+stretch(bolt,.83,42,33),
    tower,web(6)+u('M4 32 H60 V45 L54 37 L42 47 L28 39 L18 46Z',silver),factoryMoon,group(sat,'rotate(36 32 32)'),nebula,spiral+star(48,16,1.65),
    portal,constellation,stretch(luna,.8)+star(12,12,1.3)+star(13,50,1.1),
    stretch(planet,.73,23,22)+stretch(planet,.74,42,43),orb+group(orb,'rotate(120 32 32)')+group(orb,'rotate(240 32 32)')+ring(32,32,7,ink)+star(32,32,.9,white)
]
assert len(upgrades)==50
for i, shape in enumerate(upgrades):
    write('upgrade',i,shape,64)

# Argolas, fitas e divisões indicam a série e a classe sem usar cores.
classes = [finger,spool,bolt,butter,gear,spider,crown,diamond,target,luna]
for i, symbol in enumerate(classes):
    for j in range(8):
        color=[silver,white,paper,silver,paper,white,grey,ink][j]
        shape=mirror(path('M20 36 L11 59 L22 55 L28 62 L34 41Z',grey,ink,1.5)+line('M23 44 L19 54',silver,2),32)
        if j<2:
            shape+=ring(32,26,22,color)
        elif j<4:
            shape+=facet(32,26,24,6+j%2*2,color)
        else:
            p=points(32,26,25,24)
            q=points(32,26,21+j%2,24)
            shape+=poly([p[k] if k%2==0 else q[k] for k in range(24)],color,ink,2)
        shade=white if j>5 else ink
        if j>=4:
            shape+=mirror(path('M15 42 Q6 37 3 27 Q9 30 12 34 Q5 24 7 17 Q12 21 16 29Z',grey,ink,1.3),32)
        shape+=el(32,26,17,17,white,shade,1.5)
        shape+=stretch(symbol,.5,32,26)
        if j>=2:
            shape+=mirror(star(8,10,.85),32)
        for k in range(j+1):
            x=(k-j/2)*4
            y=26+(19.5**2-x*x)**.5
            shape+=dot(32+x,y,1.15,shade)
        write('medal',i*8+j,shape,64)

# Cenários verticais em três planos: céu, horizonte e detalhes em primeiro plano.
rng=Random(3701)
def scene(i,*layers):
    write('scene',i,''.join(group(s,opacity=o) for s,o in zip(layers,[.09,.15,.26])),400,700)

def place(s,x,y,scale=1,angle=0):
    return group(s, f'translate({x:g} {y:g}) rotate({angle:g}) scale({scale:g})')

def silhouette(d,fill=ink):
    return path(d,fill,none)

def panel(x,y,w,h,c=ink):
    return rect(x,y,w,h,0,c,none)

def branch(x,y,w,h,turn,c=ink):
    blade=silhouette(f'M0 0 Q{-w} {-h*.45:g} 0 {-h} Q{w} {-h*.6:g} 0 0Z',c)
    return place(blade,x,y,1,turn)

def bush(x,y,s=1):
    return place(''.join(branch(0,0,rng.randrange(10,24),rng.randrange(40,85),a) for a in range(-75,85,21)),x,y,s)

def sprout(x,y,s=1,angle=0):
    stem=line('M0 0 Q-9 -36 0 -70',ink,2)
    for n in range(5):
        stem+=branch(-4,-n*12-6,12,28,(-1)**n*53)
    stem+=branch(0,-60,10,26,9)
    return place(stem,x,y,s,angle)

pot=path('M-24 0 H24 L19 33 Q0 37 -19 33Z',paper,ink,2.5)+rect(-26,-4,52,9,3,white,ink,2.5)+line('M-21 11 H21 M-18 27 H18',grey,1.5)
plant=''.join(sprout(0,0,s,a) for s,a in [(1,25),(.85,-35),(.76,61),(.77,-63),(1.32,-8)])+pot

def cloud(x,y,s=1):
    return place(silhouette('M0 0 Q23 -12 40 -6 Q53 -26 73 -18 C92 -49 125 -39 133 -22 Q163 -24 165 -8 Q193 -10 210 0Z'),x,y,s)

def mountain(y=380):
    return place(silhouette('M-50 163 L0 133 L47 114 L94 90 L166 14 L184 11 L190 6 L211 10 L225 8 L254 36 L293 79 L325 98 L450 149 L450 220 L-50 220Z')+silhouette('M118 65 L166 14 L184 11 L190 6 L211 10 L225 8 L254 36 L284 70 L226 36 L242 61 L209 33 L203 66 L180 34 L146 75 L153 50Z',white),0,y)

def bird(x,y,s=1):
    return place(silhouette('M-22 -4 Q-9 -4 0 1 Q4 -5 16 -7 Q6 -2 1 6 Q-6 0 -22 -4Z'),x,y,s)

def pendant(x,y,s=1):
    lamp=el(0,0,34,43,paper,ink,2.6)+rect(-12,-48,24,7,1,ink)+rect(-12,41,24,7,1,ink)+line('M0 48 V60 M-3 60 V70 M3 60 V70 M0 60 V74',ink,2)
    for k in range(-4,5):
        a=33*(1-(k/5)**2)**.5
        lamp+=line(f'M{-a:g} {8*k} Q0 {8*k+7} {a:g} {8*k}',grey,1.3)
    return line(f'M{x} 0 V{y}',ink,1.5)+place(lamp,x,y,s)

def book(x,y,w,h,c=paper):
    return rect(x,y-h,w,h,2,c,ink,1.6)+line(f'M{x+1} {y-h+6} h{w-2} M{x+1} {y-5} h{w-2}',grey,1.4)+rect(x+w*.33,y-h+11,w*.34,h*.34,1,grey,none)

def books(x,y,n=5):
    z=''
    for j in range(n):
        w=rng.randrange(10,20)
        h=rng.randrange(42,69)
        z+=book(x,y,w,h,rng.choice([white,paper,silver]))
        x+=w+1
    return z

def frame(x):
    return panel(x,0,4,530)+panel(x+7,0,1,530)

window=mirror(frame(0)+frame(42)+''.join(panel(0,y,42,2) for y in range(8,517,50))+panel(21,0,1.5,530),200)+panel(0,522,400,4)+panel(0,531,400,2)+panel(0,51,400,6)+panel(0,61,400,2)
floor=line('M0 576 H400 M0 671 H400 M45 700 L109 535 M332 700 L277 535 M199 671 V700',grey,1)
room=panel(0,619,400,7)+panel(0,632,400,1)+place(plant,31,583,1.03)+books(336,619)+panel(318,610,15,9)+place(book(0,0,11,58),325,610,1,19)
shade=''.join(panel(0,8*i,400,4) for i in range(8))
scene(0, dot(295,165,46)+cloud(230,200)+mountain(367)+cloud(-40,461,1.3)+bird(94,228,.57)+bird(124,212,.4)+floor,window+shade+pendant(84,136,.84),room)

# Jardim Nebuloso
def lotus(x,y,s=1,a=0):
    return place(''.join(branch(0,0,16,36-abs(i)*.12,i) for i in range(-75,80,25))+el(0,2,20,5,ink,none),x,y,s,a)

def blossom(x,y,s=1):
    return place(radial(el(0,-6,4.5,6,paper,ink,1.2),0,0,5)+radial(dot(0,-4,.9),0,0,5)+dot(0,0,1.9),x,y,s,rng.randrange(90))

def pond(x,y,s=1):
    return place(el(0,0,56,10)+el(1,-2,42,6)+el(0,-4,33,6,silver)+lotus(-8,-5,.74),x,y,s)
def bough():
    base=silhouette('M-14 0 V285 Q20 139 128 82 L177 69 L141 73 L168 35 L114 83 L62 107 Q83 88 93 3 L84 5 L69 57 L28 107 L22 70 L12 43 L7 4Z')
    twig=line('M51 123 Q116 85 150 116 L185 110 M59 83 L42 41 L45 19 M126 79 L154 82 L197 55 M67 72 L109 40 L135 36 M33 148 L69 149 L104 201 M42 139 L49 175',ink,2.5)
    for x,y in [(140,81),(165,45),(183,65),(173,110),(130,103),(47,44),(70,29),(101,46),(134,37),(77,164),(98,188),(60,144),(42,169)]:
        twig+=branch(x,y,12,23,rng.randrange(170))+blossom(x,y,rng.uniform(.64,1.13))
    return base+twig

mist=''.join(cloud(x,y,s) for x,y,s in [(-70,230,1),(180,120,.9),(290,257,1.2),(-60,378,1),(272,463,1.2),(-70,503,1.4)])
gardenGround=pond(94,594,.9)+pond(234,661,1.27)+pond(320,576,.79)+bush(37,687,1.75)+bush(386,683,2)+bush(318,702,1.14)
scene(1,mist+mountain(405)+dot(313,137,49),group(bough(),'translate(410 -27) scale(-.84 .84)')+sprout(388,569,1.5,-20)+sprout(48,588,1.45,-24)+pond(225,551,.6)+''.join(branch(rng.randrange(390),rng.randrange(150,601),6,12,rng.randrange(180)) for _ in range(14)),bough()+gardenGround)

# Floresta Silenciosa
def pine(x,y,s=1):
    a=panel(-3,-140,6,182)
    for i in range(5):
        d=18+i*6
        y0=-181+i*23
        a+=silhouette(f'M0 {y0} Q{-d*.35} {y0+36} {-d} {y0+53} L{-d*.5} {y0+49} L{-d*.8} {y0+58} Q0 {y0+48} {d*.8} {y0+58} L{d*.5} {y0+49} L{d} {y0+53} Q{d*.35} {y0+36} 0 {y0}Z')
    return place(a,x,y,s)

def forest(y,s,n):
    return ''.join(pine(x,y+rng.randint(-15,15),s*rng.uniform(.52,1.3)) for x in range(-20,430,n))

tree=silhouette('M0 700 H74 L33 645 L22 558 L31 359 L57 300 L41 312 L25 340 L18 203 L79 131 L129 92 L71 122 L24 157 L16 0 H0Z')+line('M16 300 L37 243 L77 225 M51 151 L57 77 L39 40 M69 129 L103 131 L129 111',ink,3)+''.join(sprout(x,y,s,a) for x,y,s,a in [(19,43,1.1,67),(46,65,.71,113),(53,94,1,56),(83,117,.8,34),(93,118,.78,99),(32,243,.6,42),(48,238,.6,88)])
ground=silhouette('M0 545 Q68 612 150 629 Q229 638 400 558 V700 H0Z')
scene(2,forest(566,.77,27)+dot(112,146,59)+mist,forest(606,1.25,60)+pine(378,582,2.24)+pine(15,641,2.1)+ground+bird(281,153,.69)+bird(249,133,.53),tree+group(tree,'translate(400 -61) scale(-.8 1.15)')+bush(4,646,1.4)+bush(375,638,1.4)+bush(182,698,.9))

# Biblioteca Abandonada
def shelf(y,x=0):
    return books(x,y,7)+panel(x,y,118,5)+panel(x,y+8,118,1.5)

def bookcase(x,y,n):
    return ''.join(shelf(y+83*i,x) for i in range(n))+panel(x+112,y-74,5,83*n)
wood=bookcase(-56,54,8)+bookcase(340,68,8)+bookcase(62,53,1)+bookcase(219,52,1)
ladder=panel(0,0,7,336)+panel(55,0,7,336)+''.join(panel(0,24+j*41,62,5) for j in range(8))
reading=''.join(place(book(0,0,w,h),x,y,1,90) for x,y,w,h in [(0,602,18,99),(8,584,18,99),(18,566,14,78),(0,621,25,120)])+panel(0,646,158,5)+pendant(288,117,.75)
arch=line('M79 520 V221 A121 121 0 0 1 321 221 V520 M113 138 L200 221 L287 138 M200 101 V221 M79 221 H321 M79 514 H321',ink,4)
openBook=path('M139 620 V585 Q166 576 200 589 Q240 572 264 585 V620 Q222 612 200 625 Q174 614 139 620Z',paper,ink,2)+line('M200 589 V625',ink,1.5)+mirror(''.join(line(f'M144 {y} Q166 {y-6} 192 {y+3}',grey,1) for y in range(590,617,5)),200)
scene(3,arch+mist+dot(253,179,25)+bird(146,205,.6),wood+panel(0,625,400,6),reading+openBook+place(ladder,361,384,1,18)+sprout(30,555,1.36,-5))

# Estufa de Vidro
glass=mirror(line('M0 35 L200 0 L0 134 L0 35 M0 233 L200 0 M0 354 L200 0 M37 700 V110 M89 700 V76 M143 127 V40 M0 194 H89 M0 391 H37 M0 577 H89 M0 127 H200 M0 77 H200',ink,3),200)
def hang(x,y,s):
    return line(f'M{x} 0 V{y-99}',ink,1.5)+line(f'M{x} {y-99} L{x-25*s} {y} M{x} {y-99} L{x+25*s} {y}',ink,1.4)+place(plant,x,y,s)

shelfPlants=''.join(place(plant,x,y,s) for x,y,s in [(26,565,1.38),(380,566,1.35),(113,589,.67),(291,584,.74)])+panel(0,611,400,5)
scene(4,glass+mist+dot(298,90,56),shelfPlants+sprout(373,517,2.8,-6)+sprout(16,521,2.32,9),hang(49,165,.85)+hang(354,238,.94)+hang(278,109,.63)+bush(400,660,1.8)+bush(91,719,1.7)+bush(342,720,1.93)+bush(180,719,1.25))

# Caverna de Cristais
def crystal(x,y,s=1,angle=0):
    a=path('M-18 0 L-22 -92 L-3 -124 L22 -98 L18 0Z',paper,ink,2)
    a+=path('M-3 -124 L10 -84 L4 0 H18 L22 -98Z',silver,ink,1.6)+line('M-22 -92 L10 -84 L22 -98 M-13 -59 L-11 -25 M-11 -18 V-12',ink,1.4)
    return place(a,x,y,s,angle)
def cluster(x,y,s=1,a=0):
    return place(crystal(-16,0,1,-29)+crystal(36,0,.82,26)+crystal(9,0,1.45,8)+crystal(-15,0,.6,-15)+crystal(19,0,.54,25),x,y,s,a)

def stars(n):
    return ''.join(star(x,y,rng.uniform(.4,1.8)) for x,y in [(rng.randrange(400),rng.randrange(700)) for _ in range(n)] if abs(x-200)>120 or abs(y-350)>190)

rocks=silhouette('M0 486 L67 519 L117 579 L239 613 L355 508 L400 491 V700 H0Z M0 0 V204 L86 95 L170 32 L268 56 L400 147 V0Z')
geo=cluster(382,615,1.19,-7)+cluster(102,666,.76,14)+cluster(44,11,1.14,167)+cluster(316,10,1.05,174)
rocks+=silhouette('M0 649 L38 616 L111 645 L178 637 L214 652 L282 618 L296 652 L334 644 L400 682 V700 H0Z')
veins=path('M104 645 L177 636 L214 651 L249 637 L295 651 L334 644 L400 663 V700 H0 L22 661Z',silver,ink,1.6)+line('M104 645 L164 662 L177 636 M164 662 L214 651 L199 695 L164 662 L123 700 M199 695 L295 651 L268 700 M295 651 L333 678 L334 644 M333 678 L268 700',grey,1.5)
scene(5,rocks+stars(66)+cluster(45,584,1.51,12)+cluster(376,529,1.42,-16),geo+stars(46),cluster(17,700,1.54,-1)+cluster(353,701,1.22,-12)+cluster(391,15,1.55,175)+crystal(14,10,1.65,165)+veins+stars(26))

# Cidade Chuvosa, postes e cabos em perspectiva.
def building(x,y,w,h=700,mast=False):
    b=rect(x,y,w,h-y,0,grey,ink,2)+panel(x-2,y,w+4,4)
    if mast:
        b+=panel(x+w/3,y-11,w/3,11)+panel(x+w/2-1,y-50,2,50)+dot(x+w/2,y-50,3)
    for r in range(y+13,h,17):
        b+=path(' '.join(f'M{c} {r} h6 v8 h-6 Z' for c in range(x+7,x+w-6,12) if rng.random()<.71),paper,none)
    return b

def city(y):
    x=-10
    z=''
    while x<400:
        w=rng.randrange(36,73)
        z+=building(x,y+rng.randrange(80),w,mast=rng.random()<.37)
        x+=w
    return z

rain=''.join(line(f'M{x} {y} l-6 21',grey,rng.choice([1,1.5,2])) for x,y in [(rng.randrange(400),rng.randrange(650)) for _ in range(140)] if abs(x-200)>94 or abs(y-350)>130)
cables=line('M0 30 Q160 192 400 57 M0 50 Q142 192 400 80 M0 60 Q175 124 400 152 M0 260 Q219 235 400 60 M0 307 Q219 280 400 70',ink,1.7)
pole=panel(349,35,8,655)+panel(323,54,60,5)+panel(315,92,76,5)+panel(324,145,63,5)+''.join(panel(x,41,6,12)+panel(x,79,6,12)+panel(x,132,6,12) for x in range(328,391,24))
pole+=rect(346,166,20,52,4,grey,ink,2)+line('M353 227 Q387 220 363 175',ink,3)
perched=el(0,-6,6,10,ink,none)+dot(3,-15,5)+silhouette('M3 -16 L13 -14 L5 -11 L-8 10 L-5 -3Z')
scene(6,city(396)+cloud(229,185)+cloud(-85,238),city(483)+building(343,313,82,mast=True)+building(-17,345,74)+rain,city(603)+pole+cables+place(perched,76,82)+place(perched,106,95,.79)+place(perched,280,111,.94))

# Observatório Lunar
def moonDisk(x,y,s):
    craters=''.join(el(a,b,r,r,grey,none) for a,b,r in [(31,9,11),(34,-16,5),(16,-22,3),(-28,29,12),(-32,2,4),(-13,18,3),(-8,36,2)])
    return place(el(0,0,60,60,silver,ink,2)+craters+line('M-47 -14 Q-36 -47 -7 -49',paper,4),x,y,s)

def observatory(x,y,s):
    dome=path('M-55 0 V-68 A55 55 0 0 1 55 -68 V0Z',silver,ink,2.5)
    dome+=line('M-57 -68 H57 M-29 -68 Q-30 -109 -8 -122 M30 -68 Q30 -109 8 -122 M-14 -68 Q-13 -94 -8 -122 M-55 -50 H55 M-55 -10 H55',ink,2)
    dome+=''.join(rect(i,-44,8,25,2,grey,ink,2) for i in range(-44,50,20))
    dome+=place(rect(0,-9,75,18,3,white,ink,2)+rect(67,-12,12,24,2,grey,ink,2),4,-88,1,-39)
    return place(dome,x,y,s)

scope=line('M11 656 L57 540 L105 656 M57 549 V656 M24 624 H86',ink,5)
scope+=place(rect(-33,-15,111,30,3,paper,ink,3)+rect(61,-19,20,38,3,grey,ink,3)+rect(-58,-8,25,16,2,silver,ink,3)+rect(-18,-15,8,30,0,grey)+line('M15 -16 V-25 H-5 M4 -25 H32 M31 -30 V-20',ink,4),60,527,1.15,-37)+ring(57,540,10,grey)+dot(57,540,4,white)
# Recorte central para o palco.
arches=el(200,308,266,266,none,ink,4)+el(200,308,252,252,none,ink,1.5)+radial(line('M200 44 V65',ink,2),200,308,90)
ridge=silhouette('M0 560 Q40 604 122 609 Q240 645 308 572 L371 552 L400 565 V700 H0Z')
scene(7,stars(120)+arches+mountain(435),ridge+moonDisk(274,158,1.08)+observatory(340,580,.93)+stars(30),scope+panel(0,654,140,6)+panel(0,666,140,1.5)+stars(25))

# Espaço Infinito
def saturn(x,y,s=1,a=-23):
    p=dot(0,0,64,silver)+el(0,0,64,64,none,ink,2.5)
    for i in range(-5,6):
        y0=i*10
        w=(64**2-y0**2)**.5
        p+=line(f'M{-w:g} {y0} Q0 {y0+11} {w:g} {y0}',grey,4 if i%2 else 2)
    p+=el(0,0,124,23,none,ink,6)+el(0,0,107,18,none,ink,2.5)
    return place(p,x,y,s,a)
def constellationSpace(x,y,s=1,a=0):
    return place(line('M0 80 L35 12 L85 0 L126 25 L78 51 L35 12 M78 51 L53 97 L0 80',ink,1.6)+''.join(star(px,py,1.45) for px,py in [(0,80),(35,12),(85,0),(126,25),(78,51),(53,97)]),x,y,s,a)
comet=dot(0,0,3)+line('M0 0 L86 -71 M7 0 L29 -18 M-1 -7 L22 -26',grey,1.8)
starscape=''.join(dot(rng.randint(0,400),rng.randint(0,700),rng.uniform(.65,2.7)) for _ in range(170))
scene(8,starscape+el(200,350,259,259)+el(200,350,294,294)+el(200,350,304,304)+el(200,350,364,364),constellationSpace(285,331,.91,-10)+constellationSpace(10,475,.89,15)+stars(105)+moonDisk(401,646,1.75)+moonDisk(50,91,.73),saturn(317,122,.98,-27)+saturn(115,634,1.26,14)+place(comet,112,122)+place(comet,267,545,.62)+stars(21))

# Dimensão de Seda
def netArc(x,y,r,n=12):
    shape=''
    for k in range(1,6):
        pts=points(0,0,r*k*.2,n)
        mid=points(0,0,r*k*.155,n,-.5+1/n)
        d=f'M{pts[0][0]:.2f} {pts[0][1]:.2f}'
        for (a,b),(c,dest) in zip(mid,pts[1:]+pts[:1]):
            d+=f' Q{a:.2f} {b:.2f} {c:.2f} {dest:.2f}'
        shape+=line(d,ink,1.5)
    for a,b in pts:
        shape+=line(f'M0 0 L{a:.2f} {b:.2f}',ink,1.6)+dot(a,b,3.2)
    return place(shape,x,y)

def threadWave(x,y,s,a):
    shape=''.join(line(f'M0 {i*4} C80 {i*8+104} 226 {255-i*4} 275 180 S420 {264+i*6} 464 {242-i*4}',ink,1.1) for i in range(12))
    return place(shape,x,y,s,a)

def pendulum(x,y,s=1):
    return line(f'M{x} 0 V{y}',ink,1.2)+dot(x,y-27,2)+dot(x,y-20,4)+place(path('M0 -14 L9 0 L0 15 L-9 0Z',silver,ink,2)+star(0,0,.97,white),x,y,s)
scene(9,netArc(14,427,220,14)+netArc(329,52,198,9)+stars(60),threadWave(-85,132,1.2,-49)+threadWave(400,580,.88,142)+netArc(380,654,222,12),pendulum(42,186,1.1)+pendulum(95,119,.86)+pendulum(334,186,1.38)+pendulum(377,235,.98)+threadWave(-114,483,1.22,-12)+stars(14))
