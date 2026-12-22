import Foundation
import AVFoundation
import AppKit
let a=CommandLine.arguments
let g=AVAssetImageGenerator(asset: AVURLAsset(url:URL(fileURLWithPath:a[1])))
g.maximumSize=CGSize(width:Int(a[2])!,height:1080)
g.requestedTimeToleranceBefore=CMTime(seconds:0.1,preferredTimescale:600)
g.requestedTimeToleranceAfter=g.requestedTimeToleranceBefore
for t in a.dropFirst(3) {
 let cg=try g.copyCGImage(at:CMTime(seconds:Double(t)!,preferredTimescale:600),actualTime:nil)
 try NSBitmapImageRep(cgImage:cg).representation(using:.jpeg,properties:[.compressionFactor:0.91])!.write(to:URL(fileURLWithPath:t+".jpg"))
}
