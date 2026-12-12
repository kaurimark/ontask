import AppKit
import CoreText
import SwiftUI

/// Allo variable font (SIL OFL 1.1, Resources/OFL.txt). Axes: weight, roundness, optical size.
enum Allo {
    /// 0 is sharp, 100 is round. 60 is semi-round.
    static let roundness: CGFloat = 60

    private static let family = "Allo Variable"
    /// Registers the bundled font on first use.
    private static let available: Bool = {
        guard let url = Bundle.main.url(forResource: "AlloVariable", withExtension: "ttf") else { return false }
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        return NSFontManager.shared.availableMembers(ofFontFamily: family) != nil
    }()

    static func nsFont(_ size: CGFloat, weight: CGFloat) -> NSFont? {
        guard available else { return nil }
        let axes: [Int: CGFloat] = [
            0x7767_6874: weight,                // 'wght' 100...900
            0x524F_4E44: roundness,             // 'ROND' 0...100
            0x6F70_737A: min(max(size, 9), 32), // 'opsz' 9...32
        ]
        let tabular: [[NSFontDescriptor.FeatureKey: Int]] = [[
            .typeIdentifier: kNumberSpacingType,
            .selectorIdentifier: kMonospacedNumbersSelector,
        ]]
        let descriptor = NSFontDescriptor(fontAttributes: [
            .family: family,
            NSFontDescriptor.AttributeName(rawValue: kCTFontVariationAttribute as String): axes,
            .featureSettings: tabular,
        ])
        return NSFont(descriptor: descriptor, size: size)
    }
}

extension Font {
    /// Allo at a size and weight (100...900), with tabular digits. System rounded if Allo is missing.
    static func allo(_ size: CGFloat, weight: CGFloat = 400) -> Font {
        if let font = Allo.nsFont(size, weight: weight) { return Font(font) }
        return .system(size: size, weight: weight < 350 ? .light : weight < 550 ? .regular : .semibold, design: .rounded)
    }
}
