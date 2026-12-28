/// Which child voice speaks built-in words. Clip files end in `_girl` or `_boy`.
/// The only girl/boy type in the app, saved as `@AppStorage("childVoice")`.
enum ChildVoice: String, CaseIterable {
    case girl
    case boy
}
