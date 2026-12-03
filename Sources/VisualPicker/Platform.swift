/// Picks a value for the platform the code is compiled for.
enum Platform {
   /// Returns the value for the current platform, or the default value if no value for this platform is given.
   ///
   /// - Parameters:
   ///   - defaultValue: The value for every platform without its own value.
   ///   - mac: The value on macOS.
   ///   - vision: The value on visionOS.
   static func value<T>(default defaultValue: T, mac: T? = nil, vision: T? = nil) -> T {
      #if os(macOS)
         mac ?? defaultValue
      #elseif os(visionOS)
         vision ?? defaultValue
      #else
         defaultValue
      #endif
   }
}
