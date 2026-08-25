import SwiftUI
import MapKit

// Uzak görünümde il istatistikleri, yakınlaşınca tekil vakalar.
struct HaritaView: View {
    @State private var kamera: MapCameraPosition = .region(
        MKCoordinateRegion(center: .init(latitude: 39.0, longitude: 35.3),
                           span: .init(latitudeDelta: 12, longitudeDelta: 16)))
    @State private var yakin = false
    @State private var iller: [String: IlIstatistik] = [:]
    @State private var noktalar: [Nokta] = []
    @State private var secilen: Nokta?
    @State private var secilenIl: (ad: String, ist: IlIstatistik)?
    @State private var hata: String?
    @State private var bildirilenler: Set<String> = []

    struct IlIstatistik: Decodable {
        let toplam: Int
        let teshisler: [Teshis]
        struct Teshis: Decodable { let teshis: String; let n: Int; let yuzde: Int }
    }
    struct Nokta: Decodable, Identifiable {
        let id: String
        let enlem: Double
        let boylam: Double
        let il: String?
        let bitki: String?
        let teshis: String?
        let model_guven: Double?
        let durum: String
    }

    static let ilKoordinat: [String: CLLocationCoordinate2D] = [
        "Adana": .init(latitude: 37.0, longitude: 35.32), "Ankara": .init(latitude: 39.93, longitude: 32.86),
        "Antalya": .init(latitude: 36.89, longitude: 30.71), "Aydın": .init(latitude: 37.85, longitude: 27.85),
        "Balıkesir": .init(latitude: 39.65, longitude: 27.89), "Bursa": .init(latitude: 40.19, longitude: 29.06),
        "Çanakkale": .init(latitude: 40.15, longitude: 26.41), "Denizli": .init(latitude: 37.77, longitude: 29.09),
        "Diyarbakır": .init(latitude: 37.91, longitude: 40.24), "Gaziantep": .init(latitude: 37.07, longitude: 37.38),
        "Hatay": .init(latitude: 36.4, longitude: 36.35), "Mersin": .init(latitude: 36.8, longitude: 34.63),
        "İstanbul": .init(latitude: 41.01, longitude: 28.98), "İzmir": .init(latitude: 38.42, longitude: 27.13),
        "Kayseri": .init(latitude: 38.73, longitude: 35.49), "Konya": .init(latitude: 37.87, longitude: 32.48),
        "Malatya": .init(latitude: 38.35, longitude: 38.31), "Manisa": .init(latitude: 38.61, longitude: 27.43),
        "Muğla": .init(latitude: 37.22, longitude: 28.36), "Ordu": .init(latitude: 40.98, longitude: 37.88),
        "Rize": .init(latitude: 41.02, longitude: 40.52), "Sakarya": .init(latitude: 40.69, longitude: 30.44),
        "Samsun": .init(latitude: 41.29, longitude: 36.33), "Şanlıurfa": .init(latitude: 37.16, longitude: 38.79),
        "Tekirdağ": .init(latitude: 40.98, longitude: 27.51), "Trabzon": .init(latitude: 41.0, longitude: 39.72),
        "Van": .init(latitude: 38.49, longitude: 43.38), "Eskişehir": .init(latitude: 39.78, longitude: 30.52),
        "Erzurum": .init(latitude: 39.9, longitude: 41.27), "Kahramanmaraş": .init(latitude: 37.58, longitude: 36.93),
        "Kocaeli": .init(latitude: 40.85, longitude: 29.88), "Sivas": .init(latitude: 39.75, longitude: 37.02),
        "Tokat": .init(latitude: 40.31, longitude: 36.55), "Yalova": .init(latitude: 40.65, longitude: 29.27),
        "Afyonkarahisar": .init(latitude: 38.76, longitude: 30.54), "Isparta": .init(latitude: 37.77, longitude: 30.56),
        "Burdur": .init(latitude: 37.72, longitude: 30.29), "Edirne": .init(latitude: 41.68, longitude: 26.56),
        "Amasya": .init(latitude: 40.65, longitude: 35.83), "Çorum": .init(latitude: 40.55, longitude: 34.95),
        "Nevşehir": .init(latitude: 38.62, longitude: 34.71), "Niğde": .init(latitude: 37.97, longitude: 34.68),
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            Map(position: $kamera) {
                if yakin {
                    ForEach(noktalar) { n in
                        Annotation("", coordinate: .init(latitude: n.enlem, longitude: n.boylam)) {
                            Circle()
                                .fill(n.durum == "guvenli" ? Color.green : Color.orange)
                                .frame(width: 18, height: 18)
                                .overlay(Circle().stroke(.white, lineWidth: 2))
                                .onTapGesture { secilen = n }
                        }
                    }
                } else {
                    ForEach(Array(iller.keys), id: \.self) { il in
                        if let koord = Self.ilKoordinat[il], let ist = iller[il] {
                            Annotation("", coordinate: koord) {
                                VStack(spacing: 3) {
                                    ZStack {
                                        Circle()
                                            .fill(Color(red: 0.12, green: 0.48, blue: 0.3))
                                            .frame(width: 34, height: 34)
                                            .overlay(Circle().stroke(.white, lineWidth: 2.5))
                                            .shadow(color: .black.opacity(0.35), radius: 3, y: 1)
                                        Text("\(ist.toplam)")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundStyle(.white)
                                            .minimumScaleFactor(0.6)
                                            .frame(width: 30)
                                    }
                                    Text(il)
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundStyle(Color(red: 0.09, green: 0.3, blue: 0.19))
                                        .padding(.horizontal, 6).padding(.vertical, 2)
                                        .background(Capsule().fill(.white.opacity(0.92))
                                            .shadow(color: .black.opacity(0.25), radius: 2, y: 1))
                                }
                                .contentShape(Rectangle())
                                .onTapGesture { secilenIl = (il, ist) }
                            }
                        }
                    }
                }
            }
            .onMapCameraChange { ctx in
                yakin = ctx.region.span.latitudeDelta < 2.5
            }

            if iller.isEmpty && noktalar.isEmpty {
                Text(hata ?? "Henüz haritada vaka yok. Gönderdiğiniz fotoğraflar burada birikecek.")
                    .font(.footnote).multilineTextAlignment(.center)
                    .padding(12).background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
                    .padding()
            }
        }
        .task { await yukle() }
        .sheet(item: $secilen) { n in
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Spacer()
                    Button("Kapat") { secilen = nil }.bold()
                }
                Text(n.teshis ?? "Bilinmiyor").font(.title3).bold()
                if let b = n.bitki { Text("Bitki: \(b)") }
                if let il = n.il { Text("İl: \(il)") }
                Text(n.durum == "kesin" ? "Topluluk onaylı teşhis" :
                     "Model tahmini" + (n.model_guven.map { " (%\(Int($0 * 100)) güven)" } ?? ""))
                    .foregroundStyle(.secondary)
                Spacer()
                if bildirilenler.contains(n.id) {
                    Label("Bildiriminiz alındı", systemImage: "checkmark.circle")
                        .font(.footnote).foregroundStyle(.green)
                } else {
                    Menu {
                        ForEach(Bildirim.sebepler, id: \.self) { s in
                            Button(s) { bildir(vaka: n.id, sebep: s) }
                        }
                    } label: {
                        Label("Sorun bildir", systemImage: "exclamationmark.bubble")
                            .font(.footnote)
                    }
                }
            }
            .padding(20).presentationDetents([.fraction(0.38)])
        }
        .sheet(isPresented: Binding(get: { secilenIl != nil }, set: { if !$0 { secilenIl = nil } })) {
            if let (ad, ist) = secilenIl {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Spacer()
                        Button("Kapat") { secilenIl = nil }.bold()
                    }
                    Text(ad).font(.title2).bold()
                    Text("\(ist.toplam) vaka").foregroundStyle(.secondary)
                    ForEach(ist.teshisler, id: \.teshis) { t in
                        HStack {
                            Text(t.teshis)
                            Spacer()
                            Text("%\(t.yuzde)").bold().foregroundStyle(.green)
                        }
                    }
                    Spacer()
                }
                .padding(20).presentationDetents([.medium])
            }
        }
    }

    func bildir(vaka: String, sebep: String) {
        bildirilenler.insert(vaka)
        Bildirim.gonder(vaka: vaka, sebep: sebep)
    }

    func yukle() async {
        do {
            let (iVeri, _) = try await URLSession.shared.data(from: Gonderim.sunucu.appendingPathComponent("api/harita/iller"))
            iller = try JSONDecoder().decode([String: IlIstatistik].self, from: iVeri)
            let (nVeri, _) = try await URLSession.shared.data(from: Gonderim.sunucu.appendingPathComponent("api/harita/noktalar"))
            noktalar = try JSONDecoder().decode([Nokta].self, from: nVeri)
        } catch {
            hata = "Harita verisi alınamadı — internet bağlantısı gerekli."
        }
    }
}
