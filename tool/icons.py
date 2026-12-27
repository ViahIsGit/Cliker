from pathlib import Path
from PIL import Image
import cairosvg,io
for directory in ['android/app/src/main/res','ios/Runner/Assets.xcassets','web']:
 for p in Path(directory).rglob('*.png'):
  w=Image.open(p).width
  if 'Launch' in str(p):
   Image.new('RGB',(w,w),'white').save(p)
  else:
   data=cairosvg.svg2png(url='assets/ui/icon.svg',output_width=w,output_height=w)
   Image.open(io.BytesIO(data)).convert('RGB').save(p)
