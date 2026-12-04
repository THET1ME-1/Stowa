// Плашка подписи для ролика проверки — как подпись маршрута в приложении (review_walk_test.dart):
// тёмная плашка, жёлтая рамка, белый текст Onest 600. Нужна второй части ролика, где Stowa
// свёрнута и своей подписи не рисует; ffmpeg без freetype текст сам не пишет.
//
//   swift tool/store/caption_png.swift <текст> <ширина в точках> <масштаб> <шрифт.ttf> <выход.png>
import CoreGraphics
import CoreText
import Foundation
import ImageIO
import UniformTypeIdentifiers

let arguments = CommandLine.arguments
guard arguments.count == 6, let widthPoints = Double(arguments[2]), let scale = Double(arguments[3]) else {
  FileHandle.standardError.write("нужно: текст ширина масштаб шрифт выход\n".data(using: .utf8)!)
  exit(2)
}
let text = arguments[1]
let fontURL = URL(fileURLWithPath: arguments[4]) as CFURL
let output = URL(fileURLWithPath: arguments[5]) as CFURL

// шрифт: Onest переменный, начертание 600 — как FontWeight.w600 в приложении
guard let descriptors = CTFontManagerCreateFontDescriptorsFromURL(fontURL) as? [CTFontDescriptor], let base = descriptors.first else {
  FileHandle.standardError.write("шрифт не прочитан\n".data(using: .utf8)!)
  exit(1)
}
let weightAxis = 0x7767_6874  // 'wght'
let variation = CTFontDescriptorCreateCopyWithAttributes(base, [kCTFontVariationAttribute: [weightAxis: 600]] as CFDictionary)
let font = CTFontCreateWithFontDescriptor(variation, 15 * scale, nil)

// размеры плашки — те же числа, что в приложении: поля 14/9/14/10, рамка 1,5, скругление 14
let padLeft = 14 * scale, padTop = 9 * scale, padBottom = 10 * scale
let border = 1.5 * scale, radius = 14 * scale
let width = widthPoints * scale
let textWidth = width - 2 * padLeft - 2 * border

// высота строки 1,3 кегля, как height: 1.3 в приложении
var lineHeight = CGFloat(15 * 1.3 * scale)
let paragraph = withUnsafeBytes(of: &lineHeight) { pointer -> CTParagraphStyle in
  let settings = [
    CTParagraphStyleSetting(spec: .minimumLineHeight, valueSize: MemoryLayout<CGFloat>.size, value: pointer.baseAddress!),
    CTParagraphStyleSetting(spec: .maximumLineHeight, valueSize: MemoryLayout<CGFloat>.size, value: pointer.baseAddress!),
  ]
  return CTParagraphStyleCreate(settings, settings.count)
}
let attributed = NSAttributedString(string: text, attributes: [
  NSAttributedString.Key(kCTFontAttributeName as String): font,
  NSAttributedString.Key(kCTForegroundColorAttributeName as String): CGColor(red: 1, green: 1, blue: 1, alpha: 1),
  NSAttributedString.Key(kCTParagraphStyleAttributeName as String): paragraph,
])
let framesetter = CTFramesetterCreateWithAttributedString(attributed)
let fitted = CTFramesetterSuggestFrameSizeWithConstraints(framesetter, CFRange(location: 0, length: 0), nil, CGSize(width: textWidth, height: .greatestFiniteMagnitude), nil)
let height = ceil(fitted.height + padTop + padBottom + 2 * border)

let pixelsWide = Int(ceil(width)), pixelsHigh = Int(height)
guard let context = CGContext(data: nil, width: pixelsWide, height: pixelsHigh, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { exit(1) }

// плашка 0xE6101114 и рамка 0xFFFFD54F
let plate = CGRect(x: border / 2, y: border / 2, width: CGFloat(pixelsWide) - border, height: CGFloat(pixelsHigh) - border)
let path = CGPath(roundedRect: plate, cornerWidth: radius, cornerHeight: radius, transform: nil)
context.addPath(path)
context.setFillColor(CGColor(red: 0x10 / 255, green: 0x11 / 255, blue: 0x14 / 255, alpha: 0xE6 / 255))
context.fillPath()
context.addPath(path)
context.setStrokeColor(CGColor(red: 1, green: 0xD5 / 255, blue: 0x4F / 255, alpha: 1))
context.setLineWidth(border)
context.strokePath()

// текст: CoreText считает снизу вверх, поле — от нижнего поля плашки
let textRect = CGRect(x: border + padLeft, y: border + padBottom, width: textWidth, height: fitted.height)
let frame = CTFramesetterCreateFrame(framesetter, CFRange(location: 0, length: 0), CGPath(rect: textRect, transform: nil), nil)
CTFrameDraw(frame, context)

guard let image = context.makeImage(), let destination = CGImageDestinationCreateWithURL(output, UTType.png.identifier as CFString, 1, nil) else { exit(1) }
CGImageDestinationAddImage(destination, image, nil)
exit(CGImageDestinationFinalize(destination) ? 0 : 1)
