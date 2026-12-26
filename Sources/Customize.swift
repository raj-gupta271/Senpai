import SwiftUI
import ImageIO
import UniformTypeIdentifiers

func thumbnail(_ url: URL) -> Data? {
    let options: [CFString:Any] = [kCGImageSourceCreateThumbnailFromImageAlways:true,
        kCGImageSourceCreateThumbnailWithTransform:true,kCGImageSourceThumbnailMaxPixelSize:384]
    guard let source = CGImageSourceCreateWithURL(url as CFURL,nil),
          let image = CGImageSourceCreateThumbnailAtIndex(source,0,options as CFDictionary) else {return nil}
    return NSBitmapImageRep(cgImage:image).representation(using:.png,properties:[:])
}
func lines(_ text:String) -> [String] {
    text.components(separatedBy:.newlines).map{$0.trimmingCharacters(in:.whitespaces)}.filter{!$0.isEmpty}
}
struct Avatar: View {
    let image:NSImage?
    let start:TimeInterval
    let still:Bool
    var body: some View {
        if let image {
            TimelineView(.animation(minimumInterval:1/30,paused:still)) { context in
                let t = still ? 0 : context.date.timeIntervalSinceReferenceDate-start
                Image(nsImage:image).resizable().scaledToFit().frame(width:126,height:126)
                    .shadow(color:.black.opacity(0.25),radius:4,y:3)
                    .rotationEffect(.degrees(3*sin(t*2))).offset(y:5*sin(t*4))
                    .frame(width:150,height:150)
            }
        } else {Pip(start:start,still:still)}
    }
}
struct Customize: View {
    @ObservedObject var store:Store
    @State private var error = false
    @State private var start = Date.timeIntervalSinceReferenceDate
    @Environment(\.dismiss) var dismiss
    var body: some View {
        VStack(alignment:.leading,spacing:14) {
            Picker("Character",selection:$store.hero) {
                ForEach(Hero.allCases.filter{$0.available && ($0 != .custom || store.picture != nil)},id:\.self) { hero in
                    Text(hero.rawValue).tag(hero)
                }
            }.pickerStyle(.menu)
            HStack {
                Group {
                    if store.hero.sprite {
                        Sprite(hero:store.hero,distance:nil,right:false,still:!store.animated || NSWorkspace.shared.accessibilityDisplayShouldReduceMotion,preview:true)
                    } else if store.hero.walks {
                        Walker(hero:store.hero,distance:nil,right:false,still:!store.animated || NSWorkspace.shared.accessibilityDisplayShouldReduceMotion,preview:true)
                    } else {
                        Avatar(image:store.hero == .custom ? store.avatar : nil,start:start,still:!store.animated || NSWorkspace.shared.accessibilityDisplayShouldReduceMotion)
                    }
                }
                    .opacity(store.opacity)
                VStack(alignment:.leading,spacing:10) {
                    Text("Your character").font(.title2.bold())
                    Button("Choose image…") {
                        let dialog = NSOpenPanel()
                        dialog.allowedContentTypes = [.image]
                        guard dialog.runModal() == .OK else {return}
                        guard let url = dialog.url, let png = thumbnail(url) else {error = true; return}
                        store.cutout = nil
                        store.picture = png
                        store.hero = .custom
                        store.preparePicture()
                    }
                    if store.hero == .custom { Button("Remove photo") {store.hero = .pip; store.picture = nil; store.cutout = nil} }
                    Toggle("Remove background",isOn:$store.removeBackground)
                        .onChange(of:store.removeBackground) {store.preparePicture()}
                    if store.processing {Text("Removing background…")}
                    else if store.removeBackground && store.picture != nil && store.cutout == nil {
                        Text("No subject detected. Using original.").foregroundStyle(.secondary)
                    }
                }
            }
            HStack {
                Picker("Position",selection:$store.placement) {
                    ForEach(Placement.allCases,id:\.self) { place in Text(place.rawValue).tag(place) }
                }
                Spacer()
                Toggle("Animation",isOn:$store.animated).toggleStyle(.switch)
            }
            HStack {
                Text("Reminder opacity")
                Slider(value:$store.opacity,in:0.2...1,step:0.05)
                    .accessibilityLabel("Character, quote and button opacity")
                Text(store.opacity,format:.percent.precision(.fractionLength(0)))
                    .monospacedDigit().frame(width:48)
            }
            Divider()
            Text("Reminder quotes").font(.headline)
            Text("Enter one quote per line. Each reminder shows one at random. Leave blank to hide quotes.").foregroundStyle(.secondary)
            TextEditor(text:$store.quotes).font(.body).padding(6).frame(height:115)
                .background(Color(nsColor:.textBackgroundColor),in:RoundedRectangle(cornerRadius:8))
            HStack {
                Text("Saved automatically for all reminders").font(.caption).foregroundStyle(.secondary)
                Spacer()
                Button("Preview") {dismiss(); store.test()}.disabled(store.processing)
                Button("Done") {dismiss()}.buttonStyle(.borderedProminent)
            }
        }.padding(22).frame(width:460)
        .alert("Couldn’t open this image. Try a PNG or JPEG.",isPresented:$error){Button("OK"){}}
    }
}

import Vision
import CoreImage

func isolate(_ data: Data) -> Data? {
    let request = VNGenerateForegroundInstanceMaskRequest()
    let handler = VNImageRequestHandler(data:data)
    do {
        try handler.perform([request])
        guard let mask = request.results?.first, !mask.allInstances.isEmpty else {return nil}
        let buffer = try mask.generateMaskedImage(ofInstances:mask.allInstances,from:handler,croppedToInstancesExtent:true)
        let result = CIImage(cvPixelBuffer:buffer)
        return CIContext().pngRepresentation(of:result,format:.RGBA8,colorSpace:CGColorSpace(name:CGColorSpace.sRGB)!)
    } catch {return nil}
}
