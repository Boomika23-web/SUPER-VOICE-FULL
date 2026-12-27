import SwiftUI
#if canImport(PhotosUI)
import PhotosUI
#endif
#if canImport(UIKit)
import UIKit
#endif

// MARK: - Custom Cards & Saved Favourites Studio
// Create, edit, and delete custom offline communication cards with custom vector artwork
// or local photos imported via PhotosPicker, and manage saved favourite phrases.

struct CustomCardsView: View {
    @EnvironmentObject private var store: AppStore
    @EnvironmentObject private var speech: SpeechService
    @Environment(\.colorScheme) private var colorScheme

    enum Segment: String, CaseIterable, Identifiable {
        case custom
        case favourites

        var id: String { rawValue }

        func title(for language: SVLanguage) -> String {
            switch self {
            case .custom: return language.isTamil ? "சுய அட்டைகள்" : "My Custom Cards"
            case .favourites: return language.isTamil ? "விருப்பமானவை" : "Saved Favourites"
            }
        }
    }

    @State private var segment: Segment = .custom
    @State private var showCreateSheet = false
    @State private var editingCard: CommunicationCard?
    @State private var cardPendingDelete: CommunicationCard?

    var body: some View {
        let language = store.settings.language

        GeometryReader { geometry in
            let isWide = geometry.size.width >= 900
            let isMedium = geometry.size.width >= 580 && geometry.size.width < 900
            let columns = Array(
                repeating: GridItem(.flexible(), spacing: 16, alignment: .top),
                count: isWide ? 3 : (isMedium ? 2 : 1)
            )

            ZStack {
                SVAmbientBackground()

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        // Header + Add Button
                        HStack(alignment: .center) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(language.isTamil ? "என் அட்டைகள்" : "My Cards")
                                    .font(.system(size: store.settings.textScale.scaled(27), weight: .heavy, design: .rounded))
                                    .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                                Text(language.isTamil
                                     ? "தனிப்பட்ட அட்டைகள் மற்றும் விருப்ப வாக்கியங்கள்"
                                     : "Custom cards and saved favourites stored offline")
                                    .font(.system(size: store.settings.textScale.scaled(13), weight: .medium, design: .rounded))
                                    .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                            }

                            Spacer()

                            Button {
                                SVHaptics.soft()
                                showCreateSheet = true
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "plus")
                                        .font(.system(size: 15, weight: .heavy))
                                    Text(language.isTamil ? "புதியது" : "New Card")
                                        .font(.system(size: store.settings.textScale.chromeScaled(14), weight: .bold, design: .rounded))
                                }
                                .foregroundStyle(Color.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 11)
                                .background(Capsule().fill(SVTheme.brandGradient))
                                .shadow(color: SVTheme.brandIndigo.opacity(0.28), radius: 10, x: 0, y: 5)
                            }
                            .buttonStyle(SVPressableCardStyle(scale: 0.95))
                        }

                        // Segment Selector
                        HStack(spacing: 8) {
                            ForEach(Segment.allCases) { item in
                                let isSelected = segment == item
                                let count = item == .custom ? store.customCards.count : store.favouriteCards.count
                                Button {
                                    SVHaptics.soft()
                                    withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
                                        segment = item
                                    }
                                } label: {
                                    HStack(spacing: 7) {
                                        Image(systemName: item == .custom ? "plus.square.on.square.fill" : "star.fill")
                                            .font(.system(size: 13, weight: .bold))
                                        Text("\(item.title(for: language)) (\(count))")
                                            .font(.system(size: store.settings.textScale.chromeScaled(13), weight: .bold, design: .rounded))
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.8)
                                    }
                                    .foregroundStyle(isSelected ? Color.white : SVTheme.secondaryText(for: colorScheme))
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 11)
                                    .frame(maxWidth: .infinity)
                                    .background(
                                        Capsule()
                                            .fill(isSelected ? AnyShapeStyle(SVTheme.brandGradient) : AnyShapeStyle(Color.clear))
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(5)
                        .background(
                            Capsule()
                                .fill(SVTheme.cardSurface(for: colorScheme))
                                .overlay(Capsule().stroke(SVTheme.subtleBorder(for: colorScheme), lineWidth: 1))
                        )

                        // Active List
                        if segment == .custom {
                            if store.customCards.isEmpty {
                                emptyState(
                                    illustration: .sparkle,
                                    title: language.isTamil ? "இன்னும் சுய அட்டைகள் இல்லை" : "Create Your First Custom Card",
                                    subtitle: language.isTamil
                                        ? "உங்களுக்குத் தேவையான வாக்கியம், படம் அல்லது புகைப்படத்தைச் சேர்க்கவும். எல்லாம் இந்த iPad-இல் பாதுகாப்பாக சேமிக்கப்படும்."
                                        : "Add phrases for family names, favourite foods, routines, or photos from your library. Everything stays offline on your iPad.",
                                    showButton: true
                                )
                            } else {
                                LazyVGrid(columns: columns, spacing: 16) {
                                    ForEach(store.customCards) { card in
                                        VStack(spacing: 8) {
                                            CommunicationCardTileView(
                                                card: card,
                                                onEdit: { editingCard = card }
                                            )

                                            Button(role: .destructive) {
                                                cardPendingDelete = card
                                            } label: {
                                                Label(language.isTamil ? "நீக்கு" : "Delete Card", systemImage: "trash")
                                                    .font(.system(size: store.settings.textScale.chromeScaled(12), weight: .bold, design: .rounded))
                                                    .foregroundStyle(SVTheme.emergencyStart)
                                                    .padding(.vertical, 4)
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                }
                            }
                        } else {
                            if store.favouriteCards.isEmpty {
                                emptyState(
                                    illustration: .heart,
                                    title: language.isTamil ? "விருப்ப அட்டைகள் இல்லை" : "No Favourites Saved Yet",
                                    subtitle: language.isTamil
                                        ? "அடிக்கடி பயன்படுத்தும் அட்டைகளில் நட்சத்திரக் குறியைத் தொட்டால் அவை இங்கே தோன்றும்."
                                        : "Tap the star icon on any phrase inside a category to pin it here for quick everyday access.",
                                    showButton: false
                                )
                            } else {
                                LazyVGrid(columns: columns, spacing: 16) {
                                    ForEach(store.favouriteCards) { card in
                                        CommunicationCardTileView(
                                            card: card,
                                            onEdit: card.isCustom ? { editingCard = card } : nil
                                        )
                                    }
                                }
                            }
                        }
                    }
                    .frame(maxWidth: 1180)
                    .padding(.horizontal, isWide ? 32 : 18)
                    .padding(.top, 14)
                    .padding(.bottom, (speech.isSpeaking || speech.hasLastSpoken) ? 182 : 112)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .sheet(isPresented: $showCreateSheet) {
            CustomCardEditorSheet(initialCategory: .dailyNeeds, cardToEdit: nil)
                .environmentObject(store)
        }
        .sheet(item: $editingCard) { card in
            CustomCardEditorSheet(initialCategory: card.category, cardToEdit: card)
                .environmentObject(store)
        }
        .alert(
            language.isTamil ? "அட்டையை நீக்கவா?" : "Delete Custom Card?",
            isPresented: Binding(
                get: { cardPendingDelete != nil },
                set: { if !$0 { cardPendingDelete = nil } }
            ),
            presenting: cardPendingDelete
        ) { card in
            Button(language.isTamil ? "நீக்கு" : "Delete", role: .destructive) {
                store.deleteCustomCard(card)
                cardPendingDelete = nil
            }
            Button(language.isTamil ? "ரத்து" : "Cancel", role: .cancel) {
                cardPendingDelete = nil
            }
        } message: { card in
            Text(language.isTamil
                 ? "\"\(card.displayTitle(for: language))\" நிரந்தரமாக நீக்கப்படும்."
                 : "\"\(card.title)\" will be permanently removed from this device.")
        }
    }

    private func emptyState(illustration: SVIllustrationKind, title: String, subtitle: String, showButton: Bool) -> some View {
        VStack(spacing: 14) {
            SVIllustrationView(kind: illustration, size: 84)
            Text(title)
                .font(.system(size: store.settings.textScale.scaled(20), weight: .bold, design: .rounded))
                .foregroundStyle(SVTheme.primaryText(for: colorScheme))
                .multilineTextAlignment(.center)
            Text(subtitle)
                .font(.system(size: store.settings.textScale.scaled(14), weight: .medium, design: .rounded))
                .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                .multilineTextAlignment(.center)
                .frame(maxWidth: 440)
            if showButton {
                Button {
                    SVHaptics.soft()
                    showCreateSheet = true
                } label: {
                    Label(store.settings.language.isTamil ? "புதிய அட்டை உருவாக்கு" : "Create Custom Card", systemImage: "plus.circle.fill")
                        .font(.system(size: store.settings.textScale.chromeScaled(15), weight: .bold, design: .rounded))
                        .foregroundStyle(Color.white)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 13)
                        .background(Capsule().fill(SVTheme.brandGradient))
                }
                .buttonStyle(SVPressableCardStyle(scale: 0.95))
                .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 44)
        .padding(.horizontal, 22)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(SVTheme.cardSurface(for: colorScheme))
                .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(SVTheme.subtleBorder(for: colorScheme), lineWidth: 1))
        )
    }
}

// MARK: - Create / Edit Custom Card Sheet (Vector Artwork OR Local Photo)
struct CustomCardEditorSheet: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    let initialCategory: SVCategoryKind
    let cardToEdit: CommunicationCard?

    @State private var category: SVCategoryKind = .dailyNeeds
    @State private var title: String = ""
    @State private var spokenSentence: String = ""
    @State private var tamilTitle: String = ""
    @State private var tamilSentence: String = ""
    @State private var illustration: SVIllustrationKind = .sparkle
    @State private var newPhotoData: Data?
    @State private var removeExistingPhoto: Bool = false

    #if canImport(PhotosUI)
    @State private var selectedPhotoItem: PhotosPickerItem?
    #endif

    private var isEditing: Bool { cardToEdit != nil }

    var body: some View {
        let language = store.settings.language

        NavigationStack {
            Form {
                // Live Preview
                Section {
                    HStack(spacing: 16) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(SVDefaultData.category(for: category).softTint(for: colorScheme))
                                .frame(width: 82, height: 82)

                            previewArtwork
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text(title.trimmingCharacters(in: .whitespaces).isEmpty
                                 ? (language.isTamil ? "அட்டை முன்னோட்டம்" : "Card Preview")
                                 : title)
                                .font(.system(size: store.settings.textScale.scaled(19), weight: .bold, design: .rounded))
                                .foregroundStyle(SVTheme.primaryText(for: colorScheme))

                            Text(spokenSentence.trimmingCharacters(in: .whitespaces).isEmpty
                                 ? (title.isEmpty ? "Spoken phrase appears here" : title)
                                 : spokenSentence)
                                .font(.system(size: store.settings.textScale.scaled(13), weight: .medium, design: .rounded))
                                .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                                .lineLimit(2)

                            Text(SVDefaultData.category(for: category).displayTitle(for: language))
                                .font(.system(size: store.settings.textScale.chromeScaled(11), weight: .bold, design: .rounded))
                                .foregroundStyle(SVDefaultData.category(for: category).accentColor)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Capsule().fill(SVDefaultData.category(for: category).softTint(for: colorScheme)))
                        }
                    }
                    .padding(.vertical, 6)
                } header: {
                    Text(language.isTamil ? "முன்னோட்டம்" : "Preview")
                }

                // Phrase Inputs
                Section {
                    TextField(language.isTamil ? "ஆங்கில அட்டைத் தலைப்பு (எ.கா. I want tea)" : "Card label (e.g. I want tea)", text: $title)
                    TextField(language.isTamil ? "பேசும் வாக்கியம் (காலியாக இருந்தால் தலைப்பே பேசப்படும்)" : "Spoken text (leave empty to match label exactly)", text: $spokenSentence)
                    Picker(language.isTamil ? "பிரிவு" : "Category", selection: $category) {
                        ForEach(SVDefaultData.categories) { cat in
                            Text(cat.displayTitle(for: language)).tag(cat.id)
                        }
                    }
                } header: {
                    Text(language.isTamil ? "ஆங்கிலம் & பிரிவு" : "English Phrase & Category")
                }

                // Optional Tamil Text
                Section {
                    TextField(language.isTamil ? "தமிழ் தலைப்பு (எ.கா. தேநீர் வேண்டும்)" : "Tamil label (optional)", text: $tamilTitle)
                    TextField(language.isTamil ? "தமிழில் பேசும் வாக்கியம் (விருப்பமானது)" : "Tamil spoken sentence (optional)", text: $tamilSentence)
                } header: {
                    Text(language.isTamil ? "தமிழ் (விருப்பமானது)" : "Tamil Translation (Optional)")
                }

                // Picture Selection: Local Photo OR Custom Vector Artwork
                Section {
                    #if canImport(PhotosUI)
                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                        HStack(spacing: 10) {
                            Image(systemName: "photo.on.rectangle.angled")
                                .foregroundStyle(SVTheme.brandIndigo)
                            Text(language.isTamil ? "iPad படத்தொகுப்பிலிருந்து தேர்வு செய்" : "Choose a Local Photo")
                                .font(.system(size: store.settings.textScale.scaled(15), weight: .semibold, design: .rounded))
                        }
                    }
                    #endif

                    if hasDisplayedPhoto {
                        Button(role: .destructive) {
                            newPhotoData = nil
                            removeExistingPhoto = true
                        } label: {
                            Label(language.isTamil ? "புகைப்படத்தை நீக்கி படத்தைக் காட்டு" : "Remove Photo & Use Illustration", systemImage: "xmark.circle")
                        }
                    }

                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 12) {
                        ForEach(SVIllustrationKind.allCases) { kind in
                            let isChosen = !hasDisplayedPhoto && illustration == kind
                            Button {
                                SVHaptics.soft()
                                illustration = kind
                                newPhotoData = nil
                                removeExistingPhoto = true
                            } label: {
                                VStack(spacing: 4) {
                                    SVIllustrationView(kind: kind, size: 42)
                                    Text(kind.displayName(for: language))
                                        .font(.system(size: store.settings.textScale.chromeScaled(10), weight: .semibold, design: .rounded))
                                        .foregroundStyle(SVTheme.secondaryText(for: colorScheme))
                                        .lineLimit(1)
                                }
                                .padding(8)
                                .frame(maxWidth: .infinity)
                                .background(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(isChosen ? SVTheme.brandIndigo.opacity(0.16) : SVTheme.subtleBorder(for: colorScheme))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                .stroke(isChosen ? SVTheme.brandIndigo : Color.clear, lineWidth: 2)
                                        )
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 6)
                } header: {
                    Text(language.isTamil ? "படம் அல்லது புகைப்படம்" : "Illustration or Local Photo")
                }
            }
            .navigationTitle(isEditing
                             ? (language.isTamil ? "அட்டையைத் திருத்து" : "Edit Custom Card")
                             : (language.isTamil ? "புதிய அட்டை" : "New Custom Card"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(language.isTamil ? "ரத்து" : "Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(language.isTamil ? "சேமி" : "Save") {
                        SVHaptics.success()
                        store.saveCustomCard(
                            existingID: cardToEdit?.id,
                            category: category,
                            title: title,
                            tamilTitle: tamilTitle,
                            spokenSentence: spokenSentence,
                            tamilSentence: tamilSentence,
                            illustration: illustration,
                            newPhotoData: newPhotoData,
                            removeExistingPhoto: removeExistingPhoto
                        )
                        dismiss()
                    }
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                if let card = cardToEdit {
                    category = card.category
                    title = card.title
                    spokenSentence = card.spokenSentence
                    tamilTitle = card.tamilTitle
                    tamilSentence = card.tamilSentence
                    illustration = card.illustration
                } else {
                    category = initialCategory
                }
            }
            #if canImport(PhotosUI)
            .onChange(of: selectedPhotoItem) { newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self) {
                        await MainActor.run {
                            newPhotoData = data
                            removeExistingPhoto = false
                        }
                    }
                }
            }
            #endif
        }
    }

    private var hasDisplayedPhoto: Bool {
        if newPhotoData != nil { return true }
        if !removeExistingPhoto, let filename = cardToEdit?.localPhotoFilename, !filename.isEmpty {
            return true
        }
        return false
    }

    @ViewBuilder
    private var previewArtwork: some View {
        #if canImport(UIKit)
        if let newPhotoData, let uiImage = UIImage(data: newPhotoData) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .frame(width: 82, height: 82)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        } else if !removeExistingPhoto,
                  let filename = cardToEdit?.localPhotoFilename,
                  let savedData = store.loadLocalPhotoData(named: filename),
                  let uiImage = UIImage(data: savedData) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .frame(width: 82, height: 82)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        } else {
            SVIllustrationView(kind: illustration, size: 64)
        }
        #else
        SVIllustrationView(kind: illustration, size: 64)
        #endif
    }
}
