import Foundation

struct DaylaoStrings {
    let lang: String
    var isTr: Bool { lang == "tr" }

    func t(_ tr: String, _ en: String) -> String { isTr ? tr : en }

    var locale: Locale { Locale(identifier: isTr ? "tr_TR" : "en_US") }

    // App
    var tagline: String { t("Her günün sakin bir hikâyesi var.", "Every day holds a quiet story.") }

    // Tabs
    var tabHome: String { t("Bugün", "Today") }
    var tabJournal: String { t("Günlük", "Journal") }
    var tabCalendar: String { t("Takvim", "Calendar") }
    var tabInsights: String { t("Analiz", "Insights") }
    var tabProfile: String { t("Profil", "Profile") }

    // Greetings
    func greeting(for date: Date = Date()) -> String {
        let hour = Calendar.current.component(.hour, from: date)
        if hour < 12 { return t("Günaydın", "Good morning") }
        if hour < 18 { return t("İyi günler", "Good afternoon") }
        return t("İyi akşamlar", "Good evening")
    }

    // Home
    var howAreYou: String { t("Bugün nasıl hissediyorsun?", "How are you feeling today?") }
    var dailyPromptTitle: String { t("Günün Sorusu", "Daily Reflection") }
    var answerPrompt: String { t("Not olarak yanıtla", "Write an answer") }
    var dailyHabits: String { t("Günlük Alışkanlıklar", "Daily Habits") }
    var goalTarget: String { t("Hedef", "Goal") }
    var daysUnit: String { t("gün", "days") }
    var streakLabel: String { t("Seri", "Streak") }
    var memoriesLabel: String { t("Anı", "Memories") }
    var todayEntry: String { t("Bugünün Sayfası", "Today's Page") }
    var recentMemories: String { t("Bu Aydan Anılar", "Earlier This Month") }
    var selectMoodFirst: String { t("Önce bugünün ruh halini seç.", "Pick today's mood first.") }
    var emptyHome: String {
        t("Henüz bir anı yok. Yukarıdan ruh halini seçerek ilk sayfanı aç.",
          "No entries yet. Choose a mood above to start your first page.")
    }

    // Prompts
    var prompts: [String] {
        isTr ? [
            "Bugün seni en çok ne gülümsetti?",
            "Şu an zihnini en çok meşgul eden şey ne?",
            "Bugün kendin için yaptığın en iyi şey neydi?",
            "Yarın için kendine küçük bir niyet belirlesen ne olurdu?",
            "Bugün şükrettiğin küçük bir detay nedir?",
            "Bugünü tek bir kelimeyle anlatsan hangisi olurdu?",
            "Son zamanlarda seni en çok dinlendiren an hangisiydi?",
            "Bugün fark ettiğin veya öğrendiğin bir şey var mı?"
        ] : [
            "What made you smile the most today?",
            "What is occupying your mind the most right now?",
            "What was the kindest thing you did for yourself today?",
            "What small intention would you like to set for tomorrow?",
            "What small detail are you grateful for today?",
            "If you described today in one word, what would it be?",
            "Which recent moment brought you the most peace?",
            "What is one thing you noticed or learned today?"
        ]
    }

    func prompt(for date: Date) -> String {
        let comps = Calendar.current.dateComponents([.year, .month, .day], from: date)
        let seed = (comps.year ?? 2026) * 372 + (comps.month ?? 1) * 31 + (comps.day ?? 1)
        return prompts[abs(seed) % prompts.count]
    }

    // Moods
    func moodName(_ mood: DaylaoMood) -> String {
        switch mood {
        case .happy: return t("Neşeli", "Happy")
        case .peaceful: return t("Huzurlu", "Peaceful")
        case .hopeful: return t("Umutlu", "Hopeful")
        case .romantic: return t("Romantik", "Romantic")
        case .nostalgic: return t("Nostaljik", "Nostalgic")
        case .tired: return t("Yorgun", "Tired")
        case .sad: return t("Hüzünlü", "Sad")
        case .angry: return t("Gergin", "Tense")
        }
    }

    // Sleep
    func sleepName(_ sleep: SleepQuality) -> String {
        switch sleep {
        case .good: return t("İyi Uyku", "Good")
        case .medium: return t("Orta", "Okay")
        case .bad: return t("Kötü Uyku", "Poor")
        }
    }

    // Weather
    func weatherName(_ weather: DaylaoWeather) -> String {
        switch weather {
        case .sunny: return t("Güneşli", "Sunny")
        case .cloudy: return t("Bulutlu", "Cloudy")
        case .rainy: return t("Yağmurlu", "Rainy")
        case .snowy: return t("Karlı", "Snowy")
        case .windy: return t("Rüzgarlı", "Windy")
        case .foggy: return t("Sisli", "Foggy")
        case .hail: return t("Dolu", "Hail")
        }
    }

    // Activities
    func activityName(_ id: String) -> String {
        switch id {
        case "sport": return t("Spor", "Workout")
        case "water": return t("Su İçtim", "Hydrated")
        case "reading": return t("Okuma", "Reading")
        case "meditation": return t("Meditasyon", "Meditation")
        case "walk": return t("Yürüyüş", "Walk")
        case "sleep_health": return t("Erken Uyku", "Early Sleep")
        case "coffee": return t("Kahve", "Coffee")
        case "music": return t("Müzik", "Music")
        case "movie": return t("Film / Dizi", "Movie")
        case "gaming": return t("Oyun", "Gaming")
        case "cooking": return t("Yemek", "Cooking")
        case "art": return t("Sanat", "Art")
        case "shopping": return t("Alışveriş", "Shopping")
        case "travel": return t("Seyahat", "Travel")
        case "friends": return t("Arkadaşlar", "Friends")
        case "family": return t("Aile", "Family")
        case "partner": return t("Sevgili", "Partner")
        case "work": return t("İş", "Work")
        case "study": return t("Ders", "Study")
        case "cleaning": return t("Temizlik", "Cleaning")
        default: return id
        }
    }

    // Editor
    var sleepLabel: String { t("Uyku Kalitesi", "Sleep Quality") }
    var weatherLabel: String { t("Hava Durumu", "Weather") }
    var activitiesLabel: String { t("Aktiviteler", "Activities") }
    var storyLabel: String { t("Günün Hikâyesi", "Daily Story") }
    var generateStory: String { t("Hikâye Oluştur", "Generate") }
    var refreshStory: String { t("Yenile", "Refresh") }
    var personalNote: String { t("Kişisel Notun", "Your Note") }
    var notePlaceholder: String { t("Bugün aklından neler geçti?", "What was on your mind today?") }
    var photosLabel: String { t("Fotoğraflar", "Photos") }
    var addPhoto: String { t("Fotoğraf Ekle", "Add Photos") }
    var save: String { t("Kaydet", "Save") }
    var cancel: String { t("Vazgeç", "Cancel") }
    var delete: String { t("Sil", "Delete") }
    var deleteConfirm: String { t("Bu günün kaydını silmek istiyor musun?", "Delete this day's entry?") }

    // Journal
    var searchPlaceholder: String { t("Notlarda veya hikâyelerde ara...", "Search notes or stories...") }
    var allFilter: String { t("Tümü", "All") }
    var noMatches: String { t("Aramanla eşleşen anı bulunamadı.", "No matching memories found.") }

    // Calendar
    var monthSegment: String { t("Ay", "Month") }
    var yearSegment: String { t("Yıl (Pikseller)", "Year in Pixels") }
    var shareCard: String { t("Kartı Paylaş", "Share Card") }
    var createdWithDaylao: String { t("Daylao ile oluşturuldu", "Created with Daylao") }

    // Insights
    var smartInsights: String { t("Akıllı İçgörüler", "Smart Insights") }
    var moodTrend: String { t("Ruh Hali Eğilimi", "Mood Trend") }
    var sleepAnalysis: String { t("Uyku Analizi", "Sleep Analysis") }
    var topActivities: String { t("En Sık Aktiviteler", "Top Activities") }
    var notEnoughData: String {
        t("Grafik ve akıllı içgörüler için en az 3 gün kayıt ekle.",
          "Log at least 3 days to unlock charts and smart insights.")
    }

    // Profile & Lock
    var editProfile: String { t("Profili Düzenle", "Edit Profile") }
    var yourName: String { t("Adın", "Your Name") }
    var yourBio: String { t("Kısa Motto", "Short Motto") }
    var guestName: String { t("Gezgin", "Explorer") }
    var defaultBio: String { t("Kendi hikâyesinin yazarı", "Author of their own story") }
    var appearanceSection: String { t("Görünüm", "Appearance") }
    var themeMode: String { t("Tema Modu", "Theme Mode") }
    var colorPalette: String { t("Renk Paleti", "Color Palette") }
    var language: String { t("Dil", "Language") }
    var preferencesSection: String { t("Tercihler & Güvenlik", "Preferences & Security") }
    var dailyReminder: String { t("Günlük Hatırlatıcı", "Daily Reminder") }
    var reminderTime: String { t("Hatırlatma Saati", "Reminder Time") }
    var faceIdPinLock: String { t("Face ID & PIN Kilidi", "Face ID & PIN Lock") }
    var habitGoal: String { t("Alışkanlık Hedefi", "Habit Goal") }
    var dataSection: String { t("Veri & Dışa Aktarım", "Data & Export") }
    var exportPdf: String { t("PDF Anı Defteri Oluştur", "Export PDF Memoir") }
    var exportJson: String { t("JSON Yedek Paylaş", "Export JSON Backup") }
    var importJson: String { t("JSON Yedekten Geri Yükle", "Restore from JSON Backup") }

    // Lock screen
    var unlockTitle: String { t("Daylao Kilidini Aç", "Unlock Daylao") }
    var createPinTitle: String { t("4 Haneli PIN Belirle", "Set 4-Digit PIN") }
    var recoveryQuestionPlaceholder: String { t("Kurtarma Sorusu (ör. İlk evcil hayvanın?)", "Recovery Question (e.g. First pet?)") }
    var recoveryAnswerPlaceholder: String { t("Kurtarma Cevabı", "Recovery Answer") }
    var forgotPin: String { t("PIN'imi unuttum", "Forgot PIN") }
    var wrongPin: String { t("Hatalı PIN, tekrar dene", "Incorrect PIN, try again") }
    var wrongRecovery: String { t("Cevap eşleşmedi", "Answer did not match") }
}
