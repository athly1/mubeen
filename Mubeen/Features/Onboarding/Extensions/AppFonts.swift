import CoreText
import SwiftUI

extension Font {
    // خط ليالي: اسم التطبيق والعناوين - 34
    static let appTitle = layali(size: 34, style: .largeTitle)

    // خط النظام
    static let appMessage = Font.title2.bold()     // الوصف - 22 بولد
    static let appSubtitle = Font.title2.bold()    // بنت وولد - 22 بولد
    static let appButton = Font.body.bold()        // الزر - 17 بولد

    // يقرأ ملف الخط، وإذا ما لقاه يستخدم خط النظام
    private static func layali(size: CGFloat, style: Font.TextStyle) -> Font {
        guard let url = Bundle.main.url(forResource: "Layali-Scribble", withExtension: "ttf"),
              let fonts = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor],
              let font = fonts.first,
              let name = CTFontDescriptorCopyAttribute(font, kCTFontNameAttribute) as? String
        else { return .system(style).bold() }

        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        return .custom(name, size: size, relativeTo: style)
    }
}
