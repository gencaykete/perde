// Draws the app icon and the demo pictures. Run from the repository root: swift art/make-art.swift
import AppKit
import ImageIO
import SwiftUI
import UniformTypeIdentifiers

extension Color {
    init(_ hex: UInt32) { self.init(.sRGB, red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255) }
}

/// One half of a curtain, gathered towards its outer edge. Mirrored for the right side.
struct CurtainHalf: View {
    let folds = 5
    var body: some View {
        Canvas { context, size in
            let width = size.width / CGFloat(folds)
            for i in 0..<folds {
                let x = CGFloat(i) * width
                var fold = Path()
                fold.move(to: CGPoint(x: x, y: 0))
                fold.addLine(to: CGPoint(x: x + width + 1, y: 0))
                fold.addLine(to: CGPoint(x: x + width + 1, y: size.height - width * 0.45))
                fold.addQuadCurve(to: CGPoint(x: x, y: size.height - width * 0.45), control: CGPoint(x: x + width / 2, y: size.height + width * 0.35))
                fold.closeSubpath()
                context.fill(fold, with: .linearGradient(
                    Gradient(colors: [Color(0x8E1F3B), Color(0xE4506A), Color(0xB92F4F)]),
                    startPoint: CGPoint(x: x, y: 0), endPoint: CGPoint(x: x + width, y: 0)))
            }
        }
    }
}

struct Icon: View {
    var body: some View {
        ZStack(alignment: .top) {
            LinearGradient(colors: [Color(0x2B3A67), Color(0x18213F)], startPoint: .top, endPoint: .bottom)
            RoundedRectangle(cornerRadius: 40).fill(Color(0xFFD98A)).frame(width: 300, height: 500).padding(.top, 190)
            HStack(spacing: 70) {
                CurtainHalf().frame(width: 290, height: 560)
                CurtainHalf().scaleEffect(x: -1).frame(width: 290, height: 560)
            }.padding(.top, 160)
            Capsule().fill(Color(0xF4F1E8)).frame(width: 710, height: 44).padding(.top, 134)
        }
        .frame(width: 824, height: 824)
        .clipShape(RoundedRectangle(cornerRadius: 185, style: .continuous))
        .shadow(color: .black.opacity(0.3), radius: 12, y: 10)
        .frame(width: 1024, height: 1024)
    }
}

struct Words {
    let slide, file1, file2, file3, chat, message1, message2, before, after: String
    let pointList: [String]
    static let en = Words(slide: "Spring plan", file1: "Salary 2026.xlsx", file2: "Test results.pdf", file3: "Resignation.docx", chat: "Family", message1: "Did the doctor call back?", message2: "Not yet, I am in a meeting", before: "Before: everyone sees everything", after: "One key later", pointList: ["Launch in March", "Two new hires", "Move to weekly releases"])
    static let tr = Words(slide: "Bahar planı", file1: "Maaş 2026.xlsx", file2: "Tahlil sonucu.pdf", file3: "İstifa.docx", chat: "Aile", message1: "Doktor geri aradı mı?", message2: "Henüz değil, toplantıdayım", before: "Önce: herkes her şeyi görüyor", after: "Tek tuşla", pointList: ["Mart'ta lansman", "Ekibe iki kişi", "Haftalık sürüme geçiş"])
}

struct Scene: View {
    let words: Words
    let hidden: Bool
    let pressed: Bool

    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .topLeading) {
                if hidden { Color(0x2E3B4A) } else {
                    LinearGradient(colors: [Color(0xF6A06B), Color(0xD9607A), Color(0x5B4B9A)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    VStack(spacing: 22) { file(words.file1, Color(0x3E9B63)); file(words.file2, Color(0xD5533F)); file(words.file3, Color(0x3F73C8)) }
                        .frame(maxWidth: .infinity, alignment: .trailing).padding(.top, 52).padding(.trailing, 22)
                }
                slide.offset(x: 60, y: 76)
                if !hidden { chat.offset(x: 500, y: 250) }
                HStack {
                    Spacer()
                    Image(systemName: hidden ? "curtains.closed" : "curtains.open")
                    Text("10:24").monospacedDigit()
                }.font(.system(size: 14, weight: .medium)).foregroundStyle(.white).padding(.horizontal, 16).frame(height: 30).background(.black.opacity(0.35))
            }
            .frame(width: 960, height: 520).clipped()
            HStack(spacing: 10) {
                ForEach(["⌃", "⌥", "⌘", "P"], id: \.self) { key in
                    Text(key).font(.system(size: 20, weight: .semibold)).frame(width: 46, height: 42)
                        .foregroundStyle(pressed ? Color.white : Color(0x25304F))
                        .background(RoundedRectangle(cornerRadius: 8).fill(pressed ? Color(0xD5405F) : .white))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color(0xB9C0D0)))
                }
                Text(hidden ? words.after : words.before).font(.system(size: 21, weight: .medium)).foregroundStyle(Color(0x25304F)).padding(.leading, 14)
                Spacer()
            }.padding(.horizontal, 28).frame(width: 960, height: 80).background(Color(0xEEF0F5))
        }
    }

    private func file(_ name: String, _ color: Color) -> some View {
        VStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 5).fill(.white).frame(width: 44, height: 54)
                .overlay(alignment: .bottom) { Rectangle().fill(color).frame(height: 15).clipShape(RoundedRectangle(cornerRadius: 3)).padding(4) }
            Text(name).font(.system(size: 13, weight: .medium)).foregroundStyle(.white).shadow(radius: 2)
        }.frame(width: 130)
    }

    private func window(_ title: String, width: CGFloat, height: CGFloat, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack {
                HStack(spacing: 7) { ForEach([0xF2645A, 0xF5BE4F, 0x5FC454], id: \.self) { Circle().fill(Color(UInt32($0))).frame(width: 11, height: 11) }; Spacer() }.padding(.horizontal, 12)
                Text(title).font(.system(size: 13, weight: .semibold)).foregroundStyle(Color(0x444B5C))
            }.frame(height: 34).background(Color(0xE9EBF0))
            content().frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading).background(.white)
        }.frame(width: width, height: height).clipShape(RoundedRectangle(cornerRadius: 11)).compositingGroup().shadow(color: .black.opacity(0.35), radius: 14, y: 8)
    }

    private var slide: some View {
        window(words.slide, width: 560, height: 370) {
            VStack(alignment: .leading, spacing: 20) {
                Text(words.slide).font(.system(size: 42, weight: .bold))
                ForEach(words.pointList, id: \.self) { Text($0).font(.system(size: 22)) }
            }.foregroundStyle(Color(0x25304F)).padding(38)
        }
    }

    private var chat: some View {
        window(words.chat, width: 300, height: 210) {
            VStack(spacing: 12) {
                Text(words.message1).padding(10).background(Color(0xE6E8EE), in: RoundedRectangle(cornerRadius: 13)).frame(maxWidth: .infinity, alignment: .leading)
                Text(words.message2).foregroundStyle(.white).padding(10).background(Color(0x2F7BE8), in: RoundedRectangle(cornerRadius: 13)).frame(maxWidth: .infinity, alignment: .trailing)
            }.font(.system(size: 14)).foregroundStyle(Color(0x25304F)).padding(16)
        }
    }
}

@MainActor func render(_ view: some View, scale: CGFloat) -> CGImage {
    let renderer = ImageRenderer(content: view.environment(\.colorScheme, .light))
    renderer.scale = scale
    return renderer.cgImage!
}

func write(_ images: [(CGImage, Double)], to path: String, type: UTType) {
    let target = CGImageDestinationCreateWithURL(URL(fileURLWithPath: path) as CFURL, type.identifier as CFString, images.count, nil)!
    if type == .gif { CGImageDestinationSetProperties(target, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFLoopCount: 0]] as CFDictionary) }
    for (image, delay) in images {
        CGImageDestinationAddImage(target, image, type == .gif ? [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFDelayTime: delay]] as CFDictionary : nil)
    }
    precondition(CGImageDestinationFinalize(target), path)
}

MainActor.assumeIsolated {
    let set = FileManager.default.temporaryDirectory.appendingPathComponent("Perde-\(getpid()).iconset")
    try! FileManager.default.createDirectory(at: set, withIntermediateDirectories: true)
    for size in [16, 32, 128, 256, 512] {
        for scale in [1, 2] {
            let name = "icon_\(size)x\(size)\(scale == 2 ? "@2x" : "").png"
            write([(render(Icon(), scale: CGFloat(size * scale) / 1024), 0)], to: set.appendingPathComponent(name).path, type: .png)
        }
    }
    let tool = Process()
    tool.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
    tool.arguments = ["-c", "icns", set.path, "-o", "Resources/Perde.icns"]
    try! tool.run(); tool.waitUntilExit()
    precondition(tool.terminationStatus == 0)
    write([(render(Icon(), scale: 0.25), 0)], to: "Resources/icon.png", type: .png)

    for (name, words) in [("en", Words.en), ("tr", Words.tr)] {
        let steps: [(Bool, Bool, Double)] = [(false, false, 2.4), (false, true, 0.35), (true, true, 0.35), (true, false, 2.6), (true, true, 0.35), (false, true, 0.35)]
        write(steps.map { (render(Scene(words: words, hidden: $0.0, pressed: $0.1), scale: 1.5), $0.2) }, to: "demo/demo.\(name).gif", type: .gif)
    }
}
