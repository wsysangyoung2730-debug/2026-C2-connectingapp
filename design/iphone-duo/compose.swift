import AppKit
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

let root = CommandLine.arguments[1]
let raw = root + "/raw"
let fm = FileManager.default
func color(_ hex: String, _ alpha: CGFloat = 1) -> NSColor {
    let v = UInt32(hex, radix:16)!
    return NSColor(srgbRed: CGFloat((v >> 16) & 255)/255, green: CGFloat((v >> 8) & 255)/255, blue: CGFloat(v & 255)/255, alpha:alpha)
}
let ink = color("352C27"), brown = color("8C6248"), muted = color("857367")
let ivory = color("FBF7F0"), gold = color("EDBD61")
func rounded(_ r: CGRect, _ radius: CGFloat) -> NSBezierPath { NSBezierPath(roundedRect:r,xRadius:radius,yRadius:radius) }
func fill(_ rect:CGRect, _ c:NSColor, _ radius:CGFloat = 0) { c.setFill(); rounded(rect,radius).fill() }
func stroke(_ rect:CGRect, _ c:NSColor, _ radius:CGFloat, _ width:CGFloat) { c.setStroke();let p=rounded(rect,radius);p.lineWidth=width;p.stroke() }
func text(_ value:String, x:CGFloat, y:CGFloat, width:CGFloat, size:CGFloat, weight:String = "Bold", c:NSColor = ink, align:NSTextAlignment = .left, spacing:CGFloat = -1.4) {
    let p = NSMutableParagraphStyle(); p.alignment=align; p.lineBreakMode = .byClipping
    let font=NSFont(name:"AppleSDGothicNeo-"+weight,size:size) ?? NSFont.systemFont(ofSize:size, weight:.bold)
    let s = NSAttributedString(string:value,attributes:[.font:font,.foregroundColor:c,.paragraphStyle:p,.kern:spacing])
    let measured=s.size().width
    if measured > width + 2 { print("WARNING text overflow: \(value) width \(measured) / \(width)") }
    s.draw(in:CGRect(x:x,y:y,width:width,height:size*1.5))
}
func asset(_ path:String) -> NSImage { guard let img=NSImage(contentsOfFile:path) else { fatalError(path) }; return img }
func picture(_ image:NSImage,_ rect:CGRect,_ opacity:CGFloat=1) {
    image.draw(in:rect,from:.zero,operation:.sourceOver,fraction:opacity,respectFlipped:true,hints:[.interpolation:NSImageInterpolation.high])
}
func gradient(_ rect:CGRect,_ radius:CGFloat,_ colors:[NSColor],_ angle:CGFloat=30) {
    NSGradient(colors:colors)!.draw(in:rounded(rect,radius),angle:angle)
}
func polygon(_ pts:[CGPoint],_ c:NSColor) {
    let p=NSBezierPath();p.move(to:pts[0]);for pt in pts.dropFirst(){p.line(to:pt)};p.close();c.setFill();p.fill()
}
func withCanvas(_ w:Int,_ h:Int,_ path:String,_ draw:(CGContext)->Void) {
    let space = CGColorSpace(name: CGColorSpace.sRGB)!
    let cg=CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:space,bitmapInfo:CGImageAlphaInfo.noneSkipLast.rawValue)!
    cg.translateBy(x:0,y:CGFloat(h));cg.scaleBy(x:1,y:-1)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current=NSGraphicsContext(cgContext:cg,flipped:true)
    cg.interpolationQuality = .high
    draw(cg)
    NSGraphicsContext.restoreGraphicsState()
    let output=cg.makeImage()!
    let destination=CGImageDestinationCreateWithURL(URL(fileURLWithPath:path) as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(destination,output,nil)
    guard CGImageDestinationFinalize(destination) else { fatalError("PNG export failed") }
}
struct Panel {
    let id: String, raw: String, label: String, first: String, second: String, detail: String
    var dark: Bool = false
}
let panels: [Panel] = [
    .init(id:"01-home", raw:"home", label:"하루를 담는 곳", first:"펼칠수록 넓어지는", second:"나만의 하루", detail:"오늘의 질문과 지난 기록을 한눈에"),
    .init(id:"02-journal", raw:"journal", label:"오늘의 기록", first:"짧은 한 줄에도", second:"마음은 담기니까", detail:"질문을 읽고, 내 속도로 기록해요", dark:true),
    .init(id:"03-interests", raw:"interests", label:"나의 관심사", first:"봉투를 열면", second:"내 취향이 펼쳐져요", detail:"서로 다른 여섯 가지 관심사로 나를 소개해요"),
    .init(id:"04-discover", raw:"discover", label:"새로운 발견", first:"좋아하는 게 닮으면", second:"이야기는 가까워져요", detail:"공통 관심사가 많은 친구부터 만나보세요"),
    .init(id:"05-conversations", raw:"conversations", label:"도착한 인사", first:"반가운 안부를", second:"차곡차곡 모아요", detail:"새로 온 인사와 이어가는 대화를 한곳에"),
    .init(id:"06-chat", raw:"chat", label:"두 사람의 이야기", first:"화면은 더 넓게", second:"이야기는 더 가까이", detail:"펼친 화면에서 목록과 대화를 함께 봐요", dark:true)
]
func backdrop(_ w: CGFloat, _ h: CGFloat, dark: Bool) {
    fill(CGRect(x:0,y:0,width:w,height:h), dark ? color("593F32") : ivory)
    polygon([.init(x:0,y:h*0.65),.init(x:w,y:h*0.8),.init(x:w,y:h),.init(x:0,y:h)], dark ? color("947253",0.22) : color("E6D5BB",0.6))
    polygon([.init(x:0,y:h*0.88),.init(x:w,y:h*0.7),.init(x:w,y:h),.init(x:0,y:h)], dark ? color("E6D5BB",0.08) : color("D2B895",0.38))
}
func device(_ shot: NSImage, cg: CGContext, x: CGFloat, y: CGFloat, width: CGFloat) {
    let bezel: CGFloat = width * 0.015
    let h = width * shot.size.height / shot.size.width
    let body = CGRect(x:x-bezel,y:y-bezel,width:width+2*bezel,height:h+2*bezel)
    let radius = width * 0.06
    cg.saveGState()
    cg.setShadow(offset:CGSize(width:0,height:22),blur:40,color:color("352C27",0.2).cgColor)
    fill(body,color("605950"),radius+bezel)
    cg.restoreGState()
    stroke(body,color("C1B7AA"),radius+bezel,3)
    fill(body.insetBy(dx:5,dy:5),color("181715"),radius+bezel-5)
    cg.saveGState()
    rounded(CGRect(x:x,y:y,width:width,height:h),radius).addClip()
    picture(shot,CGRect(x:x,y:y,width:width,height:h))
    cg.restoreGState()
}
for inner in [false, true] {
    let folder = inner ? "inner" : "outer"
    let w = inner ? 2007 : 1398, h = inner ? 2853 : 2034
    for panel in panels {
        withCanvas(w,h,root+"/promo/"+folder+"/"+panel.id+".png") { cg in
            let width = CGFloat(w), height = CGFloat(h), margin = width * 0.075
            backdrop(width,height,dark:panel.dark)
            let fg = panel.dark ? ivory : ink
            text("날담",x:margin,y:height*0.035,width:width*0.4,size:width*0.033,weight:"ExtraBold",c:fg)
            text(panel.label,x:width*0.57,y:height*0.038,width:width*0.35,size:width*0.023,weight:"Medium",c:panel.dark ? gold : brown,align:.right)
            let size = width*0.066
            text(panel.first,x:margin,y:height*0.096,width:width-margin*2,size:size,weight:"ExtraBold",c:fg,spacing:-2.5)
            text(panel.second,x:margin,y:height*0.096+size*1.15,width:width-margin*2,size:size,weight:"ExtraBold",c:panel.dark ? gold : brown,spacing:-2.5)
            let detail = !inner && panel.id == "06-chat" ? "관심사가 통하는 친구와 1:1로 대화해요" : panel.detail
            text(detail,x:margin,y:height*0.218,width:width-margin*2,size:width*0.024,weight:"Medium",c:panel.dark ? color("DFCFBC") : muted,spacing:-0.6)
            let sw = width*0.665
            device(asset(raw+"/"+folder+"/"+panel.raw+".png"),cg:cg,x:(width-sw)/2,y:height*0.29,width:sw)
            text(inner ? "펼친 화면에서도, 나답게." : "손안에서 시작하는 작은 기록.",x:0,y:height*0.965,width:width,size:width*0.018,weight:"Medium",c:panel.dark ? color("DFCFBC") : muted,align:.center,spacing:0)
        }
    }
    let cw:CGFloat = 490, ch = cw * CGFloat(h)/CGFloat(w)
    withCanvas(1600,Int(160+2*(ch+65)),root+"/preview/"+folder+"-overview.png") { cg in
        fill(CGRect(x:0,y:0,width:1600,height:160+2*(ch+65)),color("E8E1D7"))
        text("날담 · iPhone Duo "+(inner ? "펼친 화면" : "접은 화면"),x:40,y:30,width:1500,size:40,weight:"ExtraBold")
        for (i,p) in panels.enumerated() {
            picture(asset(root+"/promo/"+folder+"/"+p.id+".png"),CGRect(x:40+CGFloat(i%3)*515,y:120+CGFloat(i/3)*(ch+65),width:cw,height:ch))
        }
    }
}
print("Rendered 12 promotional images and 2 contact sheets.")
