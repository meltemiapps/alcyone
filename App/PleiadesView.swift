// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import AlcyoneCore
import SwiftUI

/// Who made each picture, and under which licence. Shown under the picture and in the credits.
struct Artwork {
    let name: String, credit: String, licence: String, source: String
    static let all: [String: Artwork] = Dictionary(uniqueKeysWithValues: [
        Artwork(name: "pleiades-noirlab", credit: "NOIRLab/NSF/AURA/T.A. Rector (University of Alaska Anchorage), R. Cool (University of Arizona) and WIYN", licence: "CC BY 4.0", source: "https://noirlab.edu/public/images/noao-m45/"),
        Artwork(name: "nebra", credit: "Nebra sky disc, Landesmuseum für Vorgeschichte Halle. Photo: Shonagon", licence: "CC0", source: "https://commons.wikimedia.org/wiki/File:Himmelsscheibe_von_Nebra_-_Landesmuseum_f%C3%BCr_Vorgeschichte_in_Halle.jpg"),
        Artwork(name: "story-2-departure", credit: "Vittore Carpaccio, The Departure of Ceyx, about 1502–1507. National Gallery, London", licence: "Public domain", source: "https://commons.wikimedia.org/wiki/File:Carpaccio_-_The_Departure_of_Ceyx,_probably_about_1502-7.jpg"),
        Artwork(name: "story-1-wilson", credit: "Richard Wilson, Ceyx and Alcyone, 1768. National Museum Cardiff", licence: "Public domain", source: "https://commons.wikimedia.org/wiki/File:Richard_Wilson_(1713-1714-1782)_-_Ceyx_and_Alcyone_-_NMW_A_65_-_National_Museum_Cardiff.jpg"),
        Artwork(name: "story-4-wreck", credit: "Antonio Tempesta, The Wreck of Ceyx’s Ship, 1606. The Metropolitan Museum of Art", licence: "CC0", source: "https://commons.wikimedia.org/wiki/File:Plate_107-_The_Wreck_of_Ceyx%27s_Ship_(Ceyx_Clarium_oraculum_petens,_tempstate_in_Aegeo_mari_obruitur),_from_Ovid%27s_%27Metamorphoses%27_MET_DP866542.jpg"),
        Artwork(name: "story-3-juno", credit: "Antonio Tempesta, Alcyone Offering Prayers to Juno, 1606. The Metropolitan Museum of Art", licence: "CC0", source: "https://commons.wikimedia.org/wiki/File:Plate_108-_Alcyone_Offering_Prayers_to_Juno_(Halcyone_ob_mariti_reditum_Iunoni_supplicat),_from_Ovid%27s_%27Metamorphoses%27_MET_DP866543.jpg"),
        Artwork(name: "story-5-morpheus", credit: "Antonio Tempesta, Morpheus, as Ceyx, Appearing to Alcyone, 1606. The Metropolitan Museum of Art", licence: "CC0", source: "https://commons.wikimedia.org/wiki/File:Plate_110-_Morpheus,_as_Ceyx,_Appearing_to_Alcyone_(Morpheus_Ceycis_corpus_Halcyoni_representat),_from_Ovid%27s_%27Metamorphoses%27_MET_DP866557.jpg"),
        Artwork(name: "story-7-shore", credit: "Alcyone Finds the Body of Ceyx, about 1636–1638. Rijksmuseum", licence: "CC0", source: "https://commons.wikimedia.org/wiki/File:Alcyone_vindt_het_lichaam_van_Ceyx_Metamorfosen_van_Ovidius_(serietitel),_RP-P-2014-34-70.jpg"),
        Artwork(name: "story-8-metamorphosis", credit: "Vittore Carpaccio, The Metamorphosis of Alcyone, about 1502–1507. Philadelphia Museum of Art", licence: "Public domain", source: "https://commons.wikimedia.org/wiki/File:Carpaccio_-_The_Metamorphosis_of_Alcyone,_c._1502-1507.jpg"),
        Artwork(name: "kingfisher", credit: "Common kingfisher. Photo: Frank-2.0", licence: "CC0", source: "https://commons.wikimedia.org/wiki/File:Eisvogel_kingfisher.jpg"),
    ].map { ($0.name, $0) })
}

/// A picture with its credit underneath.
struct Picture: View {
    let name: String
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(name).resizable().scaledToFit().clipShape(.rect(cornerRadius: 18, style: .continuous))
                .overlay { RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Aegean.rim, lineWidth: 0.8) }
                .accessibilityLabel(Text(verbatim: Artwork.all[name]?.credit ?? ""))
            if let a = Artwork.all[name] {
                Text(verbatim: "\(a.credit) · \(a.licence)").font(.caption2).foregroundStyle(Color.soft)
            }
        }
    }
}

/// Everything about the Pleiades: tonight, the charts, the stars, the guide and the history.
struct PleiadesView: View {
    @Environment(Model.self) private var model
    @State private var night = 0
    @State private var chosen: Pleiades.Star?
    private var guide: PleiadesGuide { PleiadesGuide.load(language: Lang.shared.code) }

    var body: some View {
        let g = guide
        Page(title: L("The Pleiades")) {
            Picture(name: "pleiades-noirlab")
            text(g.section("about"))
            TonightCard(offset: $night)
            VStack(alignment: .leading, spacing: 10) {
                Text(L("Star chart")).font(.headline).accessibilityAddTraits(.isHeader)
                StarChart(guide: g, chosen: $chosen)
                if let s = chosen { StarNote(star: s, guide: g) } else { Text(L("Tap a star to read about it.")).font(.footnote).foregroundStyle(Color.soft) }
            }
            .glassCard()
            text(g.section("find"))
            VStack(alignment: .leading, spacing: 10) {
                Text(L("Finding the Pleiades")).font(.headline).accessibilityAddTraits(.isHeader)
                FinderChart().frame(height: 400)
                Text(L("From Orion’s Belt to Aldebaran, then on to the sisters.")).font(.footnote).foregroundStyle(Color.soft)
            }
            .glassCard()
            text(g.section("when"))
            text(g.section("eye"))
            VStack(alignment: .leading, spacing: 12) {
                Text(L("The nine stars")).font(.headline).accessibilityAddTraits(.isHeader)
                ForEach(Pleiades.stars) { s in
                    Button { chosen = s } label: { StarRow(star: s, guide: g) }.buttonStyle(.plain).accessibilityIdentifier("star-\(s.id)")
                }
            }
            .glassCard()
            ForEach(["gear", "settings", "sky", "processing"], id: \.self) { text(g.section($0)) }
            text(g.section("moon"))
            MoonPassesCard()
            text(g.section("myth"))
            text(g.section("history"))
            Picture(name: "nebra")
            NavigationLink { AlcyoneStoryView() } label: { Label(L("The story in pictures"), systemImage: "photo.on.rectangle.angled") }
                .buttonStyle(GlassButtonStyle(prominent: true)).accessibilityIdentifier("story-pictures")
            Sources()
        }
    }

    @ViewBuilder private func text(_ s: PleiadesGuide.Section?) -> some View {
        if let s {
            VStack(alignment: .leading, spacing: 10) {
                Text(s.title).font(.system(.title3, design: .serif).weight(.semibold)).accessibilityAddTraits(.isHeader)
                ForEach(s.paragraphs, id: \.self) { Text($0).font(.system(.body, design: .serif)).lineSpacing(4) }
            }
            .glassCard().accessibilityIdentifier("guide-\(s.id)")
        }
    }
}

// MARK: Tonight

@MainActor enum SkyTexts {
    static func direction(_ azimuth: Double) -> String {
        switch Int(((azimuth + 22.5).truncatingRemainder(dividingBy: 360)) / 45) {
        case 0: L("north"); case 1: L("north-east"); case 2: L("east"); case 3: L("south-east")
        case 4: L("south"); case 5: L("south-west"); case 6: L("west"); default: L("north-west")
        }
    }
    static func verdict(_ v: PleiadesNight.Verdict) -> String {
        switch v {
        case .excellent: L("A fine night: dark, the Moon down and the sisters high.")
        case .good: L("A good night for the Pleiades.")
        case .moonlit: L("The Moon brightens the sky. Fine for the eye, hard for the faint dust.")
        case .twilight: L("The sky does not get fully dark tonight.")
        case .hidden: L("The Pleiades are too close to the Sun to be seen.")
        }
    }
    static func symbol(_ v: PleiadesNight.Verdict) -> String {
        switch v { case .excellent: "sparkles"; case .good: "star.fill"; case .moonlit: "moon.fill"; case .twilight: "sun.horizon"; case .hidden: "sun.max.fill" }
    }
    static func span(_ s: PleiadesNight.Span, _ zone: TimeZone) -> String { L("\(Texts.time(s.start, zone)) to \(Texts.time(s.end, zone))") }
    static func percent(_ v: Double) -> String { v.formatted(.percent.precision(.fractionLength(0)).locale(Lang.shared.locale)) }
    static func degrees(_ v: Double, digits: Int = 0) -> String { "\(v.formatted(.number.precision(.fractionLength(digits)).locale(Lang.shared.locale)))°" }
}

struct TonightCard: View {
    @Binding var offset: Int
    @Environment(Model.self) private var model

    var body: some View {
        let place = model.state.place, zone = place.timeZone
        let day = Model.now.addingTimeInterval(Double(offset) * 86400 - (Model.now.isLateNight(in: zone) ? 86400 : 0))
        let n = PleiadesNight(evening: day, place: place)
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Button { offset -= 1 } label: { Image(systemName: "chevron.backward") }.accessibilityLabel(L("Previous night")).accessibilityIdentifier("night-back")
                Spacer()
                VStack(spacing: 2) {
                    Text(offset == 0 ? L("Tonight") : Texts.longDay(day, zone)).font(.headline)
                    Text(Texts.place(place)).font(.subheadline).foregroundStyle(Color.soft)
                }
                Spacer()
                Button { offset += 1 } label: { Image(systemName: "chevron.forward") }.accessibilityLabel(L("Next night")).accessibilityIdentifier("night-next")
            }
            .font(.title3).buttonStyle(.plain)
            if Pleiades.highest(latitude: place.latitude) < 0 {
                Label(L("The Pleiades never rise here."), systemImage: "eye.slash")
            } else {
                Label(SkyTexts.verdict(n.verdict), systemImage: SkyTexts.symbol(n.verdict)).font(.body.weight(.semibold)).foregroundStyle(Color.sunGold).accessibilityIdentifier("night-verdict")
                Divider().overlay(.white.opacity(0.3))
                if let d = n.dark { row(L("Dark sky"), SkyTexts.span(d, zone), "moon.stars.fill") }
                if n.verdict != .hidden {
                    row(L("Highest"), "\(Texts.time(n.peak, zone)) · \(SkyTexts.degrees(n.peakAltitude)) · \(SkyTexts.direction(n.peakAzimuth))", "arrow.up.circle.fill")
                    if let r = n.rise { row(L("Rises"), Texts.time(r, zone), "sunrise.fill") }
                    if let s = n.set { row(L("Sets"), Texts.time(s, zone), "sunset.fill") }
                    row(L("Best for photos"), n.best.map { SkyTexts.span($0, zone) } ?? L("No dark hours without the Moon"), "camera.fill")
                }
                row(L("Moon"), n.moonUpAtPeak ? L("\(SkyTexts.percent(n.moonLit)) lit, \(SkyTexts.degrees(n.moonDistance)) from Alcyone") : L("\(SkyTexts.percent(n.moonLit)) lit, below the horizon"),
                    n.moonWaxing ? "moonphase.waxing.gibbous" : "moonphase.waning.gibbous")
            }
        }
        .glassCard().accessibilityElement(children: .contain).accessibilityIdentifier("tonight")
    }

    private func row(_ title: String, _ value: String, _ symbol: String) -> some View {
        Label { VStack(alignment: .leading, spacing: 2) { Text(title).font(.subheadline.weight(.semibold)); Text(value).font(.subheadline).foregroundStyle(Color.soft) } }
            icon: { Image(systemName: symbol).foregroundStyle(Color.foam) }
            .accessibilityElement(children: .combine)
    }
}

extension Date {
    /// Between midnight and noon the night that matters is the one that began the evening before.
    func isLateNight(in zone: TimeZone) -> Bool { HalcyonWindow.calendar(zone).component(.hour, from: self) < 12 }
}

struct MoonPassesCard: View {
    @Environment(Model.self) private var model
    var body: some View {
        let place = model.state.place, passes = MoonPass.upcoming(from: Model.now, days: 120, place: place)
        VStack(alignment: .leading, spacing: 10) {
            Text(L("Moon near the Pleiades")).font(.headline).accessibilityAddTraits(.isHeader)
            ForEach(passes) { p in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: p.visible ? "eye.fill" : "eye.slash").foregroundStyle(p.visible ? Color.sunGold : Color.soft).frame(width: 24)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(Texts.longDay(p.closest, place.timeZone)), \(Texts.time(p.closest, place.timeZone))").font(.subheadline.weight(.semibold))
                        Text(L("\(SkyTexts.percent(p.lit)) lit, \(SkyTexts.degrees(p.distance, digits: 1)) from Alcyone")).font(.subheadline).foregroundStyle(Color.soft)
                        Text(p.visible ? L("Visible from here") : L("Not visible from here")).font(.caption).foregroundStyle(Color.soft)
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
        .glassCard().accessibilityElement(children: .contain).accessibilityIdentifier("moon-passes")
    }
}

// MARK: Stars

struct StarRow: View {
    let star: Pleiades.Star, guide: PleiadesGuide
    var body: some View {
        HStack(spacing: 12) {
            Circle().fill(Color.foam).frame(width: max(6, 22 - star.magnitude * 3), height: max(6, 22 - star.magnitude * 3)).frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(guide.name(star.id)).font(.system(.headline, design: .serif))
                Text(verbatim: "\(star.designation) · \(star.spectrum) · \(L("Magnitude \(star.magnitude.formatted(.number.precision(.fractionLength(2)).locale(Lang.shared.locale)))"))")
                    .font(.caption).foregroundStyle(Color.soft)
            }
            Spacer()
            Image(systemName: "chevron.forward").font(.caption).foregroundStyle(Color.soft)
        }
        .contentShape(.rect)
    }
}

struct StarNote: View {
    let star: Pleiades.Star, guide: PleiadesGuide
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(guide.name(star.id)).font(.system(.title3, design: .serif).weight(.semibold))
                if Lang.shared.code != "el" { Text(verbatim: star.greek).font(.system(.subheadline, design: .serif)).foregroundStyle(Color.sunGold) }
            }
            Text(verbatim: "\(star.designation) · HIP \(star.hip) · \(star.spectrum) · \(L("Magnitude \(star.magnitude.formatted(.number.precision(.fractionLength(2)).locale(Lang.shared.locale)))"))")
                .font(.caption).foregroundStyle(Color.soft)
            Text(guide.stars[star.id] ?? "").font(.system(.subheadline, design: .serif))
        }
        .padding(12).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.abyss.opacity(0.5), in: .rect(cornerRadius: 16, style: .continuous))
        .accessibilityElement(children: .combine).accessibilityIdentifier("star-note")
    }
}

/// Projects the sky onto a flat chart around a centre: north up, east to the left, as the sky looks overhead.
struct Projection {
    let ra0, dec0: Double, scale: Double, center: CGPoint
    func point(ra: Double, dec: Double) -> CGPoint {
        let r = Double.pi / 180, a = (ra - ra0) * r, d = dec * r, d0 = dec0 * r
        let c = sin(d0) * sin(d) + cos(d0) * cos(d) * cos(a)
        let x = cos(d) * sin(a) / c, y = (cos(d0) * sin(d) - sin(d0) * cos(d) * cos(a)) / c
        return CGPoint(x: center.x - x / r * scale, y: center.y - y / r * scale)
    }
}

func starColour(_ bv: Double) -> Color {
    switch bv { case ..<0: Color(hex: 0xBFD8FF); case ..<0.3: Color(hex: 0xEAF1FF); case ..<0.6: Color(hex: 0xFFF4E0); case ..<1.2: Color(hex: 0xFFE0B0); default: Color(hex: 0xFFC27A) }
}

/// The cluster from the Hipparcos and Tycho-2 catalogues, about 3.2° across, with the reflection nebulae and a camera frame.
struct StarChart: View {
    let guide: PleiadesGuide
    @Binding var chosen: Pleiades.Star?
    @State private var names = true
    @State private var lens = 0.0
    @State private var sensor = CameraFrame.Sensor.fullFrame
    @State private var zoom = 1.0
    @GestureState private var pinch = 1.0
    private let lenses = [0.0, 200, 300, 400, 600, 800]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            GeometryReader { geo in
                let side = min(geo.size.width, geo.size.height), z = min(4, max(0.5, zoom * pinch))
                let p = Projection(ra0: Pleiades.centre.ra, dec0: Pleiades.centre.dec, scale: side / 1.8 * z, center: CGPoint(x: geo.size.width / 2, y: geo.size.height / 2))
                Canvas { g, size in draw(g, size, p, z) }
                    .background(RadialGradient(colors: [Color(hex: 0x0B2547), Color(hex: 0x020914)], center: .center, startRadius: 0, endRadius: side * 0.7))
                    .clipShape(.rect(cornerRadius: 18, style: .continuous))
                    .contentShape(.rect)
                    .gesture(MagnifyGesture().updating($pinch) { v, s, _ in s = v.magnification }.onEnded { zoom = min(4, max(0.5, zoom * $0.magnification)) })
                    .onTapGesture(count: 2) { withAnimation { zoom = 1 } }
                    .onTapGesture { at in
                        let near = Pleiades.stars.map { ($0, hypot(p.point(ra: $0.ra, dec: $0.dec).x - at.x, p.point(ra: $0.ra, dec: $0.dec).y - at.y)) }.min { $0.1 < $1.1 }
                        if let n = near, n.1 < 30 { chosen = n.0 }
                    }
            }
            .aspectRatio(1, contentMode: .fit)
            .accessibilityElement().accessibilityLabel(L("Star chart of the Pleiades")).accessibilityIdentifier("star-chart")
            .accessibilityValue(Text(Pleiades.stars.map { guide.name($0.id) }.joined(separator: ", ")))
            Text(L("North up, east to the left, as in the sky. Pinch to zoom.")).font(.caption).foregroundStyle(Color.soft)
            Toggle(L("Names"), isOn: $names).font(.subheadline)
            HStack {
                Text(L("Camera frame")).font(.subheadline); Spacer()
                Picker(L("Camera frame"), selection: $lens) {
                    ForEach(lenses, id: \.self) { f in Text(f == 0 ? L("None") : L("\(Int(f)) mm")).tag(f) }
                }
                .accessibilityIdentifier("lens")
            }
            if lens > 0 {
                Picker(L("Sensor"), selection: $sensor) {
                    ForEach(CameraFrame.Sensor.allCases, id: \.self) { s in Text(sensorName(s)).tag(s) }
                }
                .pickerStyle(.segmented)
                let f = CameraFrame(focalLength: lens, sensor: sensor)
                Text(L("Field \(SkyTexts.degrees(f.field.width, digits: 1)) × \(SkyTexts.degrees(f.field.height, digits: 1)). Without tracking, up to \(f.untrackedSeconds.formatted(.number.precision(.fractionLength(1)).locale(Lang.shared.locale))) s a frame."))
                    .font(.caption).foregroundStyle(Color.soft)
            }
        }
    }

    private static let labelPlace: [String: (CGFloat, CGFloat, UnitPoint)] = [
        "Alcyone": (0, -16, .center), "Atlas": (-9, 9, .trailing), "Pleione": (-9, -7, .trailing),
        "Electra": (9, 3, .leading), "Celaeno": (9, -3, .leading), "Taygeta": (9, 0, .leading),
        "Maia": (-8, 4, .trailing), "Asterope": (0, -13, .center), "Merope": (0, 15, .center),
    ]

    private func sensorName(_ s: CameraFrame.Sensor) -> String {
        switch s { case .fullFrame: L("Full frame"); case .apsc: "APS-C"; case .microFourThirds: "MFT"; case .phone: L("Phone") }
    }

    private func draw(_ g: GraphicsContext, _ size: CGSize, _ p: Projection, _ z: Double) {
        let deg = p.scale
        // Reflection nebulae: soft blue light around the brightest stars.
        for n in Pleiades.nebulae {
            let c = p.point(ra: n.ra, dec: n.dec), r = n.radius * deg
            g.fill(Path(ellipseIn: CGRect(x: c.x - r * 1.6, y: c.y - r * 1.6, width: r * 3.2, height: r * 3.2)),
                   with: .radialGradient(Gradient(colors: [Color(hex: 0x4D8DFF).opacity(0.32), Color(hex: 0x2B5CC9).opacity(0.12), .clear]), center: c, startRadius: 0, endRadius: r * 1.6))
        }
        // Stars, larger and whiter as they get brighter.
        for s in Pleiades.field.reversed() {
            let c = p.point(ra: s.ra, dec: s.dec)
            guard c.x > -10, c.y > -10, c.x < size.width + 10, c.y < size.height + 10 else { continue }
            let r = max(0.6, (10.5 - s.mag) * 0.5) * (0.75 + 0.25 * z)
            if s.mag < 5 {
                g.fill(Path(ellipseIn: CGRect(x: c.x - r * 2.6, y: c.y - r * 2.6, width: r * 5.2, height: r * 5.2)),
                       with: .radialGradient(Gradient(colors: [starColour(s.bv).opacity(0.45), .clear]), center: c, startRadius: 0, endRadius: r * 2.6))
            }
            g.fill(Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r)), with: .color(starColour(s.bv)))
        }
        if lens > 0 {
            let f = CameraFrame(focalLength: lens, sensor: sensor).field, c = p.point(ra: Pleiades.centre.ra - 0.12, dec: Pleiades.centre.dec)
            let w = f.width * deg, h = f.height * deg
            g.stroke(Path(roundedRect: CGRect(x: c.x - w / 2, y: c.y - h / 2, width: w, height: h), cornerRadius: 4), with: .color(.sunGold), style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
        }
        guard names else { return }
        for s in Pleiades.stars {
            let c = p.point(ra: s.ra, dec: s.dec), main = s.id == "Alcyone", sel = chosen?.id == s.id
            let label = Text(main ? "★ \(guide.name(s.id).uppercased(with: Lang.shared.locale))" : guide.name(s.id))
                .font(.system(size: main ? 13 : 11, weight: main || sel ? .bold : .medium, design: .serif)).foregroundStyle(sel || main ? Color.sunGold : Color.white.opacity(0.9))
            // Each label sits on the side with room, so the close pairs (Atlas and Pleione, Electra and Celaeno) stay readable.
            let (dx, dy, anchor) = Self.labelPlace[s.id] ?? (0, -14, UnitPoint.center)
            g.draw(label, at: CGPoint(x: c.x + dx, y: c.y + dy), anchor: anchor)
            if main { g.draw(Text(verbatim: "η Tau").font(.system(size: 10, design: .serif)).foregroundStyle(Color.soft), at: CGPoint(x: c.x, y: c.y + 14)) }
            if s.id == "Merope" { g.draw(Text(verbatim: "NGC 1435").font(.system(size: 9)).foregroundStyle(Color.foam.opacity(0.8)), at: CGPoint(x: c.x, y: c.y + 28)) }
            if sel { g.stroke(Path(ellipseIn: CGRect(x: c.x - 9, y: c.y - 9, width: 18, height: 18)), with: .color(.sunGold), lineWidth: 1.2) }
        }
        g.draw(Text(verbatim: "N ↑").font(.caption2.weight(.semibold)).foregroundStyle(Color.soft), at: CGPoint(x: size.width - 22, y: 14))
        g.draw(Text(verbatim: "← E").font(.caption2.weight(.semibold)).foregroundStyle(Color.soft), at: CGPoint(x: 24, y: size.height - 12))
    }
}

/// Orion, Taurus and the way to the Pleiades.
struct FinderChart: View {
    var body: some View {
        Canvas { g, size in
            let p = Projection(ra0: 70, dec0: 18.5, scale: min(size.width / 50, size.height / 62), center: CGPoint(x: size.width / 2, y: size.height / 2))
            let pos = Dictionary(uniqueKeysWithValues: Pleiades.guides.map { ($0.id, p.point(ra: $0.ra, dec: $0.dec)) })
            for line in Pleiades.figure {
                var path = Path(); path.addLines(line.compactMap { pos[$0] })
                g.stroke(path, with: .color(.white.opacity(0.28)), lineWidth: 1)
            }
            // The pointer: along the Belt, through Aldebaran, to the cluster.
            if let a = pos["Alnilam"], let b = pos["Aldebaran"], let c = pos["Alcyone"] {
                var path = Path(); path.move(to: a); path.addLine(to: b); path.addLine(to: c)
                g.stroke(path, with: .color(.sunGold.opacity(0.75)), style: StrokeStyle(lineWidth: 1.6, dash: [5, 5]))
            }
            for s in Pleiades.guides where s.id != "Alcyone" {
                let c = pos[s.id]!, r = max(1.2, (4.6 - s.magnitude) * 1.25)
                g.fill(Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r)), with: .color(starColour(s.bv)))
                if s.id == "Aldebaran" {
                    g.draw(Text(verbatim: s.id).font(.system(size: 11, weight: .semibold)).foregroundStyle(Color.soft), at: CGPoint(x: c.x - r - 4, y: c.y), anchor: .trailing)
                } else if ["Betelgeuse", "Rigel", "Capella", "Elnath", "Mirfak", "Algol", "Bellatrix"].contains(s.id) {
                    g.draw(Text(verbatim: s.id).font(.system(size: 10)).foregroundStyle(Color.soft), at: CGPoint(x: c.x, y: c.y + r + 8))
                }
            }
            // The cluster itself, drawn from its six brightest.
            for s in Pleiades.stars.prefix(6) {
                let c = p.point(ra: s.ra, dec: s.dec)
                g.fill(Path(ellipseIn: CGRect(x: c.x - 1.6, y: c.y - 1.6, width: 3.2, height: 3.2)), with: .color(Color(hex: 0xBFD8FF)))
            }
            if let c = pos["Alcyone"] {
                g.fill(Path(ellipseIn: CGRect(x: c.x - 16, y: c.y - 16, width: 32, height: 32)), with: .radialGradient(Gradient(colors: [Color(hex: 0x4D8DFF).opacity(0.35), .clear]), center: c, startRadius: 0, endRadius: 16))
                g.draw(Text(L("The Pleiades")).font(.system(size: 12, weight: .bold, design: .serif)).foregroundStyle(Color.sunGold), at: CGPoint(x: c.x, y: c.y - 20))
            }
            if let b = pos["Alnilam"] { g.draw(Text(L("Orion’s Belt")).font(.system(size: 11, weight: .semibold, design: .serif)).foregroundStyle(Color.sunGold), at: CGPoint(x: b.x + 4, y: b.y + 18)) }
            if let h = pos["θ Tau"] { g.draw(Text(L("Hyades")).font(.system(size: 10, design: .serif)).foregroundStyle(Color.soft), at: CGPoint(x: h.x + 6, y: h.y + 16), anchor: .leading) }
        }
        .background(RadialGradient(colors: [Color(hex: 0x0B2547), Color(hex: 0x020914)], center: .center, startRadius: 0, endRadius: 320))
        .clipShape(.rect(cornerRadius: 18, style: .continuous))
        .accessibilityElement().accessibilityLabel(L("From Orion’s Belt to Aldebaran, then on to the sisters."))
        .accessibilityIdentifier("finder-chart")
    }
}

// MARK: The story in pictures

/// One scene of the story, after the design Evangelos drew for it.
struct AlcyoneStoryCard: View {
    let beatIndex: Int
    let count: Int
    let title: String
    let bodyText: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                LogoView(size: 48)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.system(.headline, design: .serif))
                    Text(L("\(beatIndex + 1) of \(count)")).font(.caption).foregroundStyle(Color.soft)
                }
            }
            Text(bodyText).font(.system(.body, design: .serif)).foregroundStyle(Color.soft).lineSpacing(4)
        }
        .padding(18).frame(maxWidth: .infinity, alignment: .leading)
        .background(LinearGradient(colors: [Color(red: 0.04, green: 0.24, blue: 0.42).opacity(0.75), Color(red: 0.12, green: 0.55, blue: 0.72).opacity(0.45)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing))
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(.white.opacity(0.25), lineWidth: 1))
        .accessibilityElement(children: .combine)
    }
}

struct AlcyoneStoryView: View {
    var body: some View {
        let story = PleiadesGuide.load(language: Lang.shared.code).story ?? []
        Page(title: L("Alcyone and Ceyx")) {
            Text(L("After Ovid, Metamorphoses, book 11")).font(.system(.subheadline, design: .serif).italic()).foregroundStyle(Color.soft)
            ForEach(Array(story.enumerated()), id: \.element.id) { i, beat in
                VStack(spacing: 10) {
                    Picture(name: beat.image)
                    AlcyoneStoryCard(beatIndex: i, count: story.count, title: beat.title, bodyText: beat.text)
                }
                .accessibilityElement(children: .contain).accessibilityIdentifier("beat-\(i + 1)")
            }
        }
    }
}

struct Sources: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(L("Pictures and data")).font(.headline)
            ForEach(Artwork.all.values.sorted { $0.name < $1.name }, id: \.name) { a in
                if let url = URL(string: a.source) { Link(destination: url) { Text(verbatim: "\(a.credit) · \(a.licence)").multilineTextAlignment(.leading) }.font(.footnote) }
            }
            Text(verbatim: "Star positions: Hipparcos (ESA 1997) and Tycho-2 (Høg et al. 2000), via VizieR, CDS Strasbourg. Sun and Moon: J. Meeus, Astronomical Algorithms.")
                .font(.footnote).foregroundStyle(Color.soft)
        }
        .glassCard()
    }
}
