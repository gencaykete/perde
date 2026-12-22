import Foundation

public enum Language: String, CaseIterable {
    case en, tr

    public static func preferred(_ languages: [String] = Locale.preferredLanguages) -> Language {
        languages.first?.lowercased().hasPrefix("tr") == true ? .tr : .en
    }
}

public struct Text {
    public let language: Language
    public init(_ language: Language = .preferred()) { self.language = language }
    private func pick(_ en: String, _ tr: String) -> String { language == .tr ? tr : en }

    public var hide: String { pick("Hide my things", "Özel şeyleri gizle") }
    public var bringBack: String { pick("Bring everything back", "Her şeyi geri getir") }
    public var hiddenNow: String { pick("Your things are hidden", "Özel şeylerin gizli") }
    public var settings: String { pick("Settings…", "Ayarlar…") }
    public var settingsTitle: String { pick("Perde Settings", "Perde Ayarları") }
    public var quit: String { pick("Quit Perde", "Perde'den Çık") }
    public var notNow: String { pick("Not now", "Şimdi değil") }
    public func sharing(_ app: String) -> String {
        pick("\(app) can see your screen. Hide your things?", "\(app) ekranını görüyor. Özel şeylerin gizlensin mi?")
    }
    public var sharingEnded: String { pick("Sharing has ended. Bring everything back?", "Paylaşım bitti. Her şey geri gelsin mi?") }

    public var desktopSection: String { pick("Desktop", "Masaüstü") }
    public var hideIcons: String { pick("Hide desktop icons and widgets", "Masaüstü simgelerini ve araç takımlarını gizle") }
    public var hideWallpaper: String { pick("Replace the wallpaper with a plain color", "Duvar kâğıdı yerine düz renk göster") }
    public var appsSection: String { pick("Apps to hide", "Gizlenecek uygulamalar") }
    public var appsEmpty: String { pick("Add the apps nobody else should see, such as Messages or Mail.", "Başkalarının görmemesi gereken uygulamaları ekle, örneğin Mesajlar veya Mail.") }
    public var addApp: String { pick("Add App…", "Uygulama Ekle…") }
    public var add: String { pick("Add", "Ekle") }
    public func remove(_ app: String) -> String { pick("Remove \(app)", "\(app) uygulamasını kaldır") }
    public var notificationsSection: String { pick("Notifications", "Bildirimler") }
    public var mute: String { pick("Silence notifications", "Bildirimleri sustur") }
    public var muteReady: String { pick("Ready. Both shortcuts were found.", "Hazır. İki kestirme de bulundu.") }
    public var muteSetup: String {
        pick("macOS only lets the Shortcuts app do this. Create two shortcuts with the “Set Focus” action:\n“\(Self.shortcutOn)” turns Do Not Disturb on, “\(Self.shortcutOff)” turns it off.",
             "macOS buna yalnızca Kestirmeler uygulamasıyla izin veriyor. “Odağı Ayarla” eylemiyle iki kestirme oluştur:\n“\(Self.shortcutOn)” Rahatsız Etme'yi açsın, “\(Self.shortcutOff)” kapatsın.")
    }
    public var openShortcuts: String { pick("Open Shortcuts", "Kestirmeler'i Aç") }
    public var checkAgain: String { pick("Check Again", "Yeniden Denetle") }
    public var muteFailed: String { pick("Notifications are not silenced", "Bildirimler susturulmadı") }
    public var unmuteFailed: String { pick("Do Not Disturb may still be on", "Rahatsız Etme hâlâ açık olabilir") }
    public var generalSection: String { pick("General", "Genel") }
    public var offer: String { pick("Ask when an app starts sharing the screen", "Bir uygulama ekranı paylaşmaya başlayınca sor") }
    public var offerNote: String {
        pick("macOS has no official way to detect this, so do not rely on it alone.", "macOS bunun için resmî bir yol sunmuyor, yalnızca buna güvenme.")
    }
    public var login: String { pick("Open at login", "Oturum açılınca başlat") }
    public var shortcutNote: String { pick("Hide or bring back from anywhere with ⌃⌥⌘P.", "⌃⌥⌘P ile her yerden gizle veya geri getir.") }

    public static let shortcutOn = "Perde On"
    public static let shortcutOff = "Perde Off"
}
