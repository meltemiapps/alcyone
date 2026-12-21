// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import AlcyoneCore
import SwiftUI

extension Article.Topic {
    var symbol: String {
        switch self { case .myth: "heart.fill"; case .history: "building.columns.fill"; case .science: "chart.xyaxis.line"; case .bird: "bird.fill"; case .stars: "sparkles"; case .places: "map.fill"; case .advice: "checklist" }
    }
}

struct StoriesView: View {
    var body: some View {
        Page(title: L("Stories")) {
            NavigationLink { AlcyoneStoryView() } label: {
                feature("story-8-metamorphosis", L("Alcyone and Ceyx"), L("The story in pictures"))
            }
            .buttonStyle(.plain).accessibilityIdentifier("open-story-pictures")
            NavigationLink { PleiadesView() } label: {
                feature("pleiades-noirlab", L("The Pleiades"), L("Find, watch and photograph the Seven Sisters"))
            }
            .buttonStyle(.plain).accessibilityIdentifier("open-pleiades")
            ForEach(Library.articles(language: Lang.shared.code)) { a in
                NavigationLink {
                    Page(title: a.title) {
                        LogoView(size: 120).padding(.vertical, 8)
                        VStack(alignment: .leading, spacing: 14) {
                            Text(a.title).font(.system(.largeTitle, design: .serif).weight(.semibold)).accessibilityAddTraits(.isHeader)
                            ForEach(a.paragraphs, id: \.self) { Text($0).font(.system(.body, design: .serif)).lineSpacing(5) }
                        }
                        .glassCard(padding: 20)
                    }
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: a.id.symbol).font(.title2).foregroundStyle(Color.sunGold).frame(width: 36)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(a.title).font(.system(.title3, design: .serif).weight(.semibold))
                            Text(a.paragraphs.first ?? "").font(.subheadline).foregroundStyle(Color.soft).lineLimit(2)
                        }
                        .multilineTextAlignment(.leading).frame(maxWidth: .infinity, alignment: .leading)
                        Image(systemName: "chevron.forward").foregroundStyle(Color.soft)
                    }
                    .glassCard()
                }
                .buttonStyle(.plain).accessibilityIdentifier("story-\(a.id.rawValue)")
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(L("Sources")).font(.headline)
                ForEach(Self.sources, id: \.0) { name, url in
                    if let url = URL(string: url) { Link(destination: url) { Text(verbatim: name).multilineTextAlignment(.leading) }.font(.footnote) }
                }
            }
            .glassCard()
        }
    }
    private func feature(_ image: String, _ title: String, _ subtitle: String) -> some View {
        ZStack(alignment: .bottomLeading) {
            Color.clear.frame(maxWidth: .infinity).frame(height: 170)
                .overlay { Image(image).resizable().scaledToFill().allowsHitTesting(false) }
                .clipped()
            LinearGradient(colors: [.clear, Color.abyss.opacity(0.9)], startPoint: .center, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(.title2, design: .serif).weight(.semibold))
                Text(subtitle).font(.subheadline).foregroundStyle(Color.soft)
            }
            .padding(16)
        }
        .clipShape(.rect(cornerRadius: 24, style: .continuous))
        .contentShape(.rect(cornerRadius: 24, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(Aegean.rim, lineWidth: 0.8) }
        .accessibilityElement(children: .combine)
    }

    static let sources = [("Ovid, Metamorphoses, book 11", "https://en.wikipedia.org/wiki/Alcyone_and_Ceyx"),
                          ("Aristotle, History of Animals, book 5", "https://www.loebclassics.com/view/aristotle-history_animals/1965/pb_LCL438.119.xml"),
                          ("Simonides, fragment on the halcyon days", "https://www.loebclassics.com/abstract/simonides-fragments/1991/pb_LCL476.373.xml"),
                          ("Prezerakos & Katsanos (2025), Halcyon Days in Athens", "https://www.mdpi.com/3042-5743/35/1/60"),
                          ("BirdLife International, Alcedo atthis", "https://datazone.birdlife.org/species/factsheet/common-kingfisher-alcedo-atthis")]
}
