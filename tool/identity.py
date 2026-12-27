from svgpathtools import parse_path,Path
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
from fontTools.pens.svgPathPen import SVGPathPen
from pathlib import Path as File
import re, math, wave, struct, random
from xml.etree import ElementTree as E
def save(name,s,w=128,h=None):
 File('assets/'+name+'.svg').write_text(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h or w}">{s}</svg>')
raw=File('assets/spider/emoji_u1f577.svg').read_text()
p=parse_path(E.fromstring(raw)[0].attrib['d'])
for i,(a,b) in enumerate(zip([0,11,20,28,35,43,52,61],[11,20,28,34,43,52,61,67])):
 save('spider/leg'+str(i),f'<path fill="#868686" d="{Path(*p[a:b]).d()} L61 73Z"/>')
body=raw[raw.index('<path',raw.index('<path')+1):raw.index('<ellipse')].replace('#616569','#626262').replace('#4E4D50','#404040').replace('#888A8A','#909090')
eyes=raw[raw.index('<ellipse'):raw.index('</svg>')].replace('#050402','#090909')
for x,y in [(52.6,74),(65.5,76),(46,71),(73,74)]:
 eyes+=f'<circle cx="{x}" cy="{y}" r="1" fill="#fff"/>'
save('spider/body',body)
save('spider/eyes',eyes)
for i in range(1,10):
 s=''
 for j in range(i+2):
  s+=f'<path transform="rotate({360*j/(i+2)} 65 35)" d="M65 20 Q{65+i} 28 65 35 Q{65-i} 28 65 20Z"/>'
 save('spider/stage'+str(i),'<g fill="#eee" fill-opacity=".74">'+s+'</g>')
icons={
'play':'M7 4Q5 3 5 6V18Q5 21 7 20L20 13Q22 12 20 11Z',
'volume':'M3 9H7L12 5V19L7 15H3Z M16 9Q19 12 16 15 M19 5Q25 12 19 19',
'mute':'M3 9H7L12 5V19L7 15H3Z M16 10L21 15M16 15L21 10',
'gear':'M10 2H14L15 5L17 6L20 5L22 9L20 11V13L22 15L20 19L17 18L15 19L14 22H10L9 19L7 18L4 19L2 15L4 13V11L2 9L4 5L7 6L9 5Z M15.5 12A3.5 3.5 0 1 0 8.5 12A3.5 3.5 0 1 0 15.5 12',
'gift':'M2 8H22V12H2Z M4 12V21H20V12M12 8V21M12 8C2 8 4 1 8 3Q11 4 12 8C22 8 20 1 16 3Q13 4 12 8',
'collection':'M12 2L22 7.5L12 13L2 7.5Z M2 12L12 17.5L22 12M2 16.5L12 22L22 16.5',
'trophy':'M6 3H18V8Q18 15 12 16Q6 15 6 8Z M6 5H2Q2 12 7 12M18 5H22Q22 12 17 12M12 16V20M8 21H16',
'stats':'M3 21V12H7V21ZM10 21V3H14V21ZM17 21V8H21V21Z',
'style':'M8 3Q12 10 16 3L22 6L20 11L17 10V21H7V10L4 11L2 6Z',
'up':'M3 12L12 3L21 12M3 20L12 11L21 20',
'profile':'M16 7A4 4 0 1 1 8 7A4 4 0 1 1 16 7M4 21C4 11 20 11 20 21Z',
'bolt':'M14 2L4 14H11L10 22L20 10H13Z',
'silk':'M22 12A10 10 0 1 1 2 12A10 10 0 1 1 22 12M5 5Q14 5 22 12M2 9Q14 9 20 18M3 14Q12 14 16 21M11 2L8 5M17 3L13 6M21 7L19 9M4 18L8 15M8 21L12 17',
'gem':'M12 2L21 12L12 22L3 12Z M3 12H21M12 2L9 12L12 22L15 12Z',
'cocoon':'M12 2C22 2 24 22 12 22S2 2 12 2M6 6L20 13M4 11L19 18M5 17L18 7M8 21L20 12',
'star':'M12 1Q12 12 23 12Q12 12 12 23Q12 12 1 12Q12 12 12 1',
'check':'M4 12L10 18L20 6',
'back':'M15 5L8 12L15 19',
'next':'M9 5L16 12L9 19',
'thread':'M12 0V24',
'games':'M8 6H16Q20 6 21 11L22 17Q21 22 16 16H8Q3 22 2 17L3 11Q4 6 8 6 M6 11H10M8 9V13M15 12H15.1M18 10H18.1'
}
for k,d in icons.items():
 save('ui/'+k,f'<path d="{d}" stroke="#191919" stroke-linecap="round" stroke-linejoin="round" stroke-width="1.65" fill="{"#191919" if k in ["play","star"] else "none"}"/>',24)
def web(n,r):
 s=''
 for i in range(8):
  def pt(j,l):
   t=math.pi*j/4
   return f'{12+l*math.cos(t):.3f} {12+l*math.sin(t):.3f}'
  s+='M12 12L'+pt(i,r)
  for j in range(n):
   l=r*(1-j/n)
   s+='M'+pt(i,l)+'Q'+pt(i+.5,l*.7)+' '+pt(i+1,l)
 return s
for n,k in [(2,'mark'),(4,'web'),(7,'lace')]:
 save('ui/'+k,f'<path d="{web(n,11)}" stroke="#191919" stroke-width="{2.5/n}" fill="none"/>',24)
save('ui/empty','<path d="M12 0V8'+web(2,4)+'" stroke="#696969" stroke-width=".6" fill="none"/>',24)
save('ui/icon','<rect width="128" height="128" fill="#f7f7f7"/><path d="M65 0V45" stroke="#666" stroke-width="2"/><g transform="translate(13 9) scale(.8)">'+raw[raw.index('<path'):raw.index('</svg>')].replace('#616569','#626262').replace('#4E4D50','#404040').replace('#888A8A','#909090').replace('#050402','#090909')+'</g>')
x=0;s=''; centres=[]
for name,weight in [('Spider',950),('Clicker',670)]:
 font=instantiateVariableFont(TTFont('assets/font/Nunito.ttf'),{'wght':weight,'opsz':12})
 gs=font.getGlyphSet()
 for c in name:
  g=gs[font.getBestCmap()[ord(c)]]
  pen=SVGPathPen(gs);g.draw(pen)
  centres.append(x+g.width/2)
  s+=f'<path transform="translate({x} 795) scale(1 -1)" d="{pen.getCommands()}"/>'
  x+=g.width-26
print(centres,x,font['head'].unitsPerEm)
a,b=centres[2],centres[8]
save('ui/logo',f'<path fill="none" stroke="#191919" stroke-width="13" d="M{a} 113 Q{(a+b)/2} -67 {b} 113 M{b} 113Q{b+420} 26 {centres[10]} 85"/>'+s,x+95,1050)
for i,f in enumerate([490,784,1046]):
 with wave.open('assets/sound/'+str(i)+'.wav','wb') as w:
  w.setparams((1,2,22050,0,'NONE',''))
  for n in range(3300+i*2200):
   t=n/22050
   v=(math.sin(math.tau*f*t*(1+.05*math.exp(-t*40)))+.32*math.sin(math.tau*f*2*t))*math.exp(-t*(42-i*12))*min(1,t*600)
   w.writeframesraw(struct.pack('<h',int(v*12000)))
