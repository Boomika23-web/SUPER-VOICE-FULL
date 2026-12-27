import Foundation
import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

// MARK: - Central Offline Application Store
// Persists custom cards, favourites, recent phrases, typed history, settings,
// and imported local photos completely offline using UserDefaults JSON & Documents directory.

@MainActor
final class AppStore: ObservableObject {
    @Published var customCards: [CommunicationCard] = []
    @Published var favouriteIDs: Set<String> = []
    @Published var recentCardIDs: [String] = []
    @Published var typedHistory: [String] = []
    @Published var sentenceTokens: [SentenceToken] = []
    @Published var settings: SVAppSettings = SVAppSettings()

    private let customCardsKey = "sv_custom_cards_v1"
    private let favouritesKey = "sv_favourite_ids_v1"
    private let recentsKey = "sv_recent_ids_v1"
    private let typedHistoryKey = "sv_typed_history_v1"
    private let settingsKey = "sv_settings_v1"
    private let defaults = UserDefaults.standard
    private let maxRecentCount = 8
    private let maxTypedHistoryCount = 15

    init() {
        loadAll()
    }

    // MARK: - Derived Collections
    var categories: [CommunicationCategory] {
        SVDefaultData.categories
    }

    var allCards: [CommunicationCard] {
        SVDefaultData.defaultCards + customCards
    }

    func cards(for category: SVCategoryKind) -> [CommunicationCard] {
        allCards.filter { $0.category == category }
    }

    var quickPhrases: [CommunicationCard] {
        SVDefaultData.quickPhraseIDs.compactMap { id in
            allCards.first(where: { $0.id == id })
        }
    }

    var emergencyCards: [CommunicationCard] {
        SVDefaultData.emergencyCardIDs.compactMap { id in
            allCards.first(where: { $0.id == id })
        }
    }

    var favouriteCards: [CommunicationCard] {
        allCards.filter { favouriteIDs.contains($0.id) }
    }

    var recentCards: [CommunicationCard] {
        recentCardIDs.compactMap { id in
            allCards.first(where: { $0.id == id })
        }
    }

    // MARK: - Favourites
    func isFavourite(_ cardID: String) -> Bool {
        favouriteIDs.contains(cardID)
    }

    func toggleFavourite(_ cardID: String) {
        if favouriteIDs.contains(cardID) {
            favouriteIDs.remove(cardID)
        } else {
            favouriteIDs.insert(cardID)
        }
        saveFavourites()
    }

    // MARK: - Recently Spoken History
    func recordSpokenCard(_ card: CommunicationCard) {
        recentCardIDs.removeAll(where: { $0 == card.id })
        recentCardIDs.insert(card.id, at: 0)
        if recentCardIDs.count > maxRecentCount {
            recentCardIDs = Array(recentCardIDs.prefix(maxRecentCount))
        }
        saveRecents()
    }

    // MARK: - Type & Speak History (Unicode-Safe Offline Persistence)
    func recordTypedPhrase(_ text: String) {
        let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return }
        typedHistory.removeAll(where: { $0 == cleaned })
        typedHistory.insert(cleaned, at: 0)
        if typedHistory.count > maxTypedHistoryCount {
            typedHistory = Array(typedHistory.prefix(maxTypedHistoryCount))
        }
        saveTypedHistory()
    }

    func removeTypedPhrase(_ text: String) {
        typedHistory.removeAll(where: { $0 == text })
        saveTypedHistory()
    }

    func clearTypedHistory() {
        typedHistory.removeAll()
        saveTypedHistory()
    }

    // MARK: - Custom Cards CRUD
    func saveCustomCard(
        existingID: String?,
        category: SVCategoryKind,
        title: String,
        tamilTitle: String,
        spokenSentence: String,
        tamilSentence: String,
        illustration: SVIllustrationKind,
        newPhotoData: Data?,
        removeExistingPhoto: Bool
    ) {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }

        // Keep displayed text and spoken text identical unless the user explicitly types a different sentence.
        let finalSentence = spokenSentence.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? trimmedTitle
            : spokenSentence.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedTamilTitle = tamilTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalTamilSentence = tamilSentence.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? trimmedTamilTitle
            : tamilSentence.trimmingCharacters(in: .whitespacesAndNewlines)

        if let existingID, let index = customCards.firstIndex(where: { $0.id == existingID }) {
            var updated = customCards[index]
            updated.category = category
            updated.title = trimmedTitle
            updated.tamilTitle = trimmedTamilTitle
            updated.spokenSentence = finalSentence
            updated.tamilSentence = finalTamilSentence
            updated.illustration = illustration

            if let newPhotoData {
                if let oldFile = updated.localPhotoFilename {
                    deleteLocalPhoto(named: oldFile)
                }
                updated.localPhotoFilename = saveLocalPhoto(data: newPhotoData)
            } else if removeExistingPhoto, let oldFile = updated.localPhotoFilename {
                deleteLocalPhoto(named: oldFile)
                updated.localPhotoFilename = nil
            }

            customCards[index] = updated
        } else {
            let photoFile = newPhotoData.flatMap { saveLocalPhoto(data: $0) }
            let newCard = CommunicationCard(
                id: "custom_\(UUID().uuidString)",
                category: category,
                title: trimmedTitle,
                tamilTitle: trimmedTamilTitle,
                spokenSentence: finalSentence,
                tamilSentence: finalTamilSentence,
                illustration: illustration,
                imageAssetName: nil,
                localPhotoFilename: photoFile,
                isCustom: true
            )
            customCards.insert(newCard, at: 0)
        }

        saveCustomCards()
    }

    func deleteCustomCard(_ card: CommunicationCard) {
        guard card.isCustom else { return }
        if let filename = card.localPhotoFilename {
            deleteLocalPhoto(named: filename)
        }
        customCards.removeAll(where: { $0.id == card.id })
        favouriteIDs.remove(card.id)
        recentCardIDs.removeAll(where: { $0 == card.id })
        saveCustomCards()
        saveFavourites()
        saveRecents()
    }

    // MARK: - Sentence Builder Actions
    func addToken(_ token: SentenceToken) {
        let copy = SentenceToken(
            id: UUID().uuidString,
            label: token.label,
            tamilLabel: token.tamilLabel,
            spokenWord: token.spokenWord,
            tamilWord: token.tamilWord,
            illustration: token.illustration,
            category: token.category,
            imageAssetName: token.imageAssetName,
            localPhotoFilename: token.localPhotoFilename
        )
        sentenceTokens.append(copy)
    }

    func addCardToSentence(_ card: CommunicationCard) {
        let token = SentenceToken(
            label: card.title,
            tamilLabel: card.tamilTitle,
            spokenWord: card.spokenSentence,
            tamilWord: card.tamilSentence,
            illustration: card.illustration,
            category: card.category,
            imageAssetName: card.imageAssetName,
            localPhotoFilename: card.localPhotoFilename
        )
        sentenceTokens.append(token)
    }

    func applySentenceTemplate(tokenIDs: [String]) {
        let tokens = tokenIDs.compactMap { id in
            SVDefaultData.coreBuilderTokens.first(where: { $0.id == id })
        }
        sentenceTokens = tokens.map { token in
            SentenceToken(
                label: token.label,
                tamilLabel: token.tamilLabel,
                spokenWord: token.spokenWord,
                tamilWord: token.tamilWord,
                illustration: token.illustration,
                category: token.category,
                imageAssetName: token.imageAssetName,
                localPhotoFilename: token.localPhotoFilename
            )
        }
    }

    func removeToken(id: String) {
        sentenceTokens.removeAll(where: { $0.id == id })
    }

    func moveTokenLeft(id: String) {
        guard let index = sentenceTokens.firstIndex(where: { $0.id == id }), index > 0 else { return }
        sentenceTokens.swapAt(index, index - 1)
    }

    func moveTokenRight(id: String) {
        guard let index = sentenceTokens.firstIndex(where: { $0.id == id }), index < sentenceTokens.count - 1 else { return }
        sentenceTokens.swapAt(index, index + 1)
    }

    func clearSentence() {
        sentenceTokens.removeAll()
    }

    func assembledSentence(for language: SVLanguage) -> String {
        let words = sentenceTokens
            .map { $0.displaySpoken(for: language).trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        guard !words.isEmpty else { return "" }

        let joined = words.joined(separator: " ")
        if let last = joined.last, ".!?".contains(last) {
            return joined
        }
        return joined
    }

    // MARK: - Settings
    func updateLanguage(_ language: SVLanguage) {
        settings.language = language
        saveSettings()
    }

    func updateSelectedVoice(_ voiceID: String, for languageCode: String) {
        settings.setSelectedVoiceID(voiceID, for: languageCode)
        saveSettings()
    }

    func saveSettings() {
        if let data = try? JSONEncoder().encode(settings) {
            defaults.set(data, forKey: settingsKey)
        }
    }

    func resetAllUserSettings() {
        settings = SVAppSettings()
        saveSettings()
    }

    func clearFavouritesAndRecents() {
        favouriteIDs.removeAll()
        recentCardIDs.removeAll()
        saveFavourites()
        saveRecents()
    }

    // MARK: - Offline Local Photo Storage (Documents/SuperVoiceCardPhotos)
    private var photosDirectoryURL: URL {
        let base = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        let folder = base.appendingPathComponent("SuperVoiceCardPhotos", isDirectory: true)
        if !FileManager.default.fileExists(atPath: folder.path) {
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        }
        return folder
    }

    private func saveLocalPhoto(data: Data) -> String? {
        let filename = "\(UUID().uuidString).jpg"
        let destination = photosDirectoryURL.appendingPathComponent(filename)

        #if canImport(UIKit)
        if let uiImage = UIImage(data: data),
           let compressed = uiImage.jpegData(compressionQuality: 0.78) {
            do {
                try compressed.write(to: destination, options: .atomic)
                return filename
            } catch {
                return nil
            }
        }
        #endif

        do {
            try data.write(to: destination, options: .atomic)
            return filename
        } catch {
            return nil
        }
    }

    func loadLocalPhotoData(named filename: String?) -> Data? {
        guard let filename, !filename.isEmpty else { return nil }
        let url = photosDirectoryURL.appendingPathComponent(filename)
        return try? Data(contentsOf: url)
    }

    private func deleteLocalPhoto(named filename: String) {
        let url = photosDirectoryURL.appendingPathComponent(filename)
        try? FileManager.default.removeItem(at: url)
    }

    // MARK: - Persistence Load / Save
    private func loadAll() {
        if let data = defaults.data(forKey: customCardsKey),
           let decoded = try? JSONDecoder().decode([CommunicationCard].self, from: data) {
            customCards = decoded
        }
        if let data = defaults.data(forKey: favouritesKey),
           let decoded = try? JSONDecoder().decode([String].self, from: data) {
            favouriteIDs = Set(decoded)
        }
        if let data = defaults.data(forKey: recentsKey),
           let decoded = try? JSONDecoder().decode([String].self, from: data) {
            recentCardIDs = decoded
        }
        if let data = defaults.data(forKey: typedHistoryKey),
           let decoded = try? JSONDecoder().decode([String].self, from: data) {
            typedHistory = decoded
        }
        if let data = defaults.data(forKey: settingsKey),
           let decoded = try? JSONDecoder().decode(SVAppSettings.self, from: data) {
            settings = decoded
        }
    }

    private func saveCustomCards() {
        if let data = try? JSONEncoder().encode(customCards) {
            defaults.set(data, forKey: customCardsKey)
        }
    }

    private func saveFavourites() {
        if let data = try? JSONEncoder().encode(Array(favouriteIDs)) {
            defaults.set(data, forKey: favouritesKey)
        }
    }

    private func saveRecents() {
        if let data = try? JSONEncoder().encode(recentCardIDs) {
            defaults.set(data, forKey: recentsKey)
        }
    }

    private func saveTypedHistory() {
        if let data = try? JSONEncoder().encode(typedHistory) {
            defaults.set(data, forKey: typedHistoryKey)
        }
    }
}
