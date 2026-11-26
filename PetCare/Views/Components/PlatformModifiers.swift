import SwiftUI

/// Невеликі обгортки, що ізолюють iOS-специфічні модифікатори (проєкт також збирається під macOS).
extension View {
    func inlineNavigationTitle() -> some View {
        #if os(iOS)
        return navigationBarTitleDisplayMode(.inline)
        #else
        return self
        #endif
    }

    func largeNavigationTitle() -> some View {
        #if os(iOS)
        return navigationBarTitleDisplayMode(.large)
        #else
        return self
        #endif
    }

    /// Цифрова клавіатура для числових полів.
    func numericKeyboard() -> some View {
        #if os(iOS)
        return keyboardType(.numberPad)
        #else
        return self
        #endif
    }
}
