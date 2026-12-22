import Foundation
import ImageIO
import UniformTypeIdentifiers
let dest=CGImageDestinationCreateWithURL(URL(fileURLWithPath:"Schlag.gif") as CFURL,UTType.gif.identifier as CFString,29,nil)!
CGImageDestinationSetProperties(dest,[kCGImagePropertyGIFDictionary:[kCGImagePropertyGIFLoopCount:0]] as CFDictionary)
for n in 0...28 {
 let file=String(format:"aFrame%02d.png",n)
 let src=CGImageSourceCreateWithURL(URL(fileURLWithPath:file) as CFURL,nil)!
 let cg=CGImageSourceCreateThumbnailAtIndex(src,0,[kCGImageSourceCreateThumbnailFromImageAlways:true,kCGImageSourceThumbnailMaxPixelSize:720] as CFDictionary)!
 CGImageDestinationAddImage(dest,cg,[kCGImagePropertyGIFDictionary:[kCGImagePropertyGIFDelayTime:n==28 ? 0.85 : 0.02]] as CFDictionary)
}
print(CGImageDestinationFinalize(dest))
