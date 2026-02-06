import Foundation

/// URLs for legal documents. Update these when you host Privacy Policy and Terms on your website.
/// Use the same URLs in App Store Connect (App Information / Privacy Policy URL and Terms of Use).
enum LegalURLs {
    /// Privacy Policy. Replace with your live URL once hosted (e.g. https://www.goatapp.com/privacy).
    static var privacyPolicy: URL? {
        URL(string: "https://www.goatapp.com/privacy")
    }

    /// Terms and Conditions. Replace with your live URL once hosted (e.g. https://www.goatapp.com/terms).
    static var termsAndConditions: URL? {
        URL(string: "https://www.goatapp.com/terms")
    }
}
