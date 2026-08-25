import SwiftUI
import PhotosUI

struct ContentView: View {
    @AppStorage("sartlarKabul") private var sartlarKabul = false

    var body: some View {
        if !sartlarKabul {
            OnayView()
        } else {
            TabView {
                TeshisView()
                    .tabItem { Label("Teşhis", systemImage: "camera.viewfinder") }
                HaritaView()
                    .tabItem { Label("Harita", systemImage: "map") }
                RehberView()
                    .tabItem { Label("Rehber", systemImage: "book") }
            }
            .tint(.green)
            .onAppear { Gonderim.paylasilan.kuyruguDene() }
        }
    }
}

// MARK: - Teşhis ekranı
struct TeshisView: View {
    @State private var secilen: PhotosPickerItem?
    @State private var goruntu: UIImage?
    @State private var bulgular: [Bulgu] = []
    @State private var calisiyor = false
    @State private var hata: String?
    @State private var kameraAcik = false
    @State private var detay: Bulgu?
    @State private var gonderildi = false
    @State private var urunSecici = false
    @ObservedObject private var gonderim = Gonderim.paylasilan

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if let goruntu {
                        ZStack(alignment: .topTrailing) {
                            GoruntuVeKutular(goruntu: goruntu, bulgular: bulgular)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                            Button { sifirla() } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.title)
                                    .symbolRenderingMode(.palette)
                                    .foregroundStyle(.white, .black.opacity(0.55))
                            }
                            .padding(10)
                            .accessibilityLabel("Sonucu kapat")
                        }
                    } else {
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color(.secondarySystemBackground))
                            .frame(height: 280)
                            .overlay {
                                VStack(spacing: 10) {
                                    Image(systemName: "leaf.fill")
                                        .font(.system(size: 52)).foregroundStyle(.green)
                                    Text("Hastalıklı yaprağın fotoğrafını çekin")
                                        .font(.headline)
                                    Text("Tek yaprağı yakından ve net çekin.\nTeşhis internetsiz, anında yapılır.")
                                        .font(.subheadline).foregroundStyle(.secondary)
                                        .multilineTextAlignment(.center)
                                }
                            }
                    }

                    if calisiyor { ProgressView("İnceleniyor…") }
                    if let hata { Text(hata).foregroundStyle(.red).font(.footnote) }

                    ForEach(bulgular) { b in
                        Button { detay = b } label: {
                            HStack {
                                Image(systemName: b.hastalik
                                      ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(b.hastalik ? .orange : .green)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(b.turkce).bold().foregroundStyle(.primary)
                                    Text(b.hastalik ? "Ne yapmalı? — dokunun" : "Sağlıklı görünüyor")
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text("%\(Int(b.guven * 100))")
                                    .monospacedDigit().foregroundStyle(.secondary)
                                Image(systemName: "chevron.right")
                                    .font(.caption).foregroundStyle(.tertiary)
                            }
                            .padding(14)
                            .background(Color(.secondarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }

                    if goruntu != nil && !calisiyor {
                        if bulgular.isEmpty && hata == nil {
                            Text("Bu fotoğrafta tanıyabildiğim bir yaprak bulamadım.")
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                        Button {
                            if bitkiVarMi() { urunSecici = true }
                            else { hata = "Bu fotoğrafta bitki görünmüyor. Lütfen yaprağın fotoğrafını gönderin." }
                        } label: {
                            Label(gonderildi ? "Topluluğa gönderildi ✓" : "Emin değilim — Topluluğa Sor",
                                  systemImage: gonderildi ? "checkmark" : "person.3")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .disabled(gonderildi)
                        Text("Fotoğrafınız internet olunca uzman havuzuna gönderilir; en az 5 kişi aynı teşhiste birleşince sonuç kesinleşir ve haritaya işlenir.")
                            .font(.caption2).foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }

                    if gonderim.bekleyen > 0 {
                        Label("\(gonderim.bekleyen) fotoğraf internet bekliyor",
                              systemImage: "wifi.slash")
                            .font(.caption).foregroundStyle(.orange)
                    }

                    HStack(spacing: 12) {
                        Button { kameraAcik = true } label: {
                            Label("Fotoğraf Çek", systemImage: "camera.fill")
                                .font(.headline)
                                .frame(maxWidth: .infinity, minHeight: 30)
                        }
                        .buttonStyle(.borderedProminent)

                        PhotosPicker(selection: $secilen, matching: .images) {
                            Label("Galeri", systemImage: "photo")
                                .font(.headline)
                                .frame(maxWidth: .infinity, minHeight: 30)
                        }
                        .buttonStyle(.bordered)
                    }
                }
                .padding()
            }
            .navigationTitle("Tarım Doktoru")
        }
        .onChange(of: secilen) { _, yeni in
            guard let yeni else { return }
            Task {
                if let veri = try? await yeni.loadTransferable(type: Data.self),
                   let img = UIImage(data: veri) {
                    await incele(img)
                }
            }
        }
        .fullScreenCover(isPresented: $kameraAcik) {
            KameraView { img in
                kameraAcik = false
                if let img { Task { await incele(img) } }
            }
            .ignoresSafeArea()
        }
        .sheet(item: $detay) { b in BulguDetay(bulgu: b) }
        .sheet(isPresented: $urunSecici) {
            UrunSecici { urun in
                urunSecici = false
                if let urun { toplulugaGonder(bitki: urun) }
            }
        }
    }

    private func sifirla() {
        goruntu = nil; bulgular = []; hata = nil; gonderildi = false; secilen = nil
    }

    // Basit cihaz içi ön kontrol: model bir şey bulduysa ya da kare yeterince yeşilse bitki say
    private func bitkiVarMi() -> Bool {
        if let img = goruntu, Teshis.insanVarMi(img) { return false }
        if !bulgular.isEmpty { return true }
        guard let img = goruntu, let kucuk = img.cgImage else { return false }
        let boyut = 64
        guard let ctx = CGContext(data: nil, width: boyut, height: boyut, bitsPerComponent: 8,
                                  bytesPerRow: boyut * 4, space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { return true }
        ctx.draw(kucuk, in: CGRect(x: 0, y: 0, width: boyut, height: boyut))
        guard let veri = ctx.data else { return true }
        let p = veri.bindMemory(to: UInt8.self, capacity: boyut * boyut * 4)
        var yesil = 0
        for i in stride(from: 0, to: boyut * boyut * 4, by: 4) {
            let r = Double(p[i]), g = Double(p[i + 1]), b = Double(p[i + 2])
            if g > 60 && g > r * 1.1 && g > b * 1.1 { yesil += 1 }
        }
        return Double(yesil) / Double(boyut * boyut) >= 0.15
    }

    @MainActor
    private func incele(_ img: UIImage) async {
        goruntu = img; bulgular = []; hata = nil; gonderildi = false; calisiyor = true
        if Teshis.insanVarMi(img) {
            hata = "Bu fotoğrafta insan görünüyor; teşhis yapılmadı. Hastalıklı yaprağı yakından çekin."
        } else {
            do { bulgular = try await Teshis.calistir(goruntu: img) }
            catch { hata = "Teşhis yapılamadı: \(error.localizedDescription)" }
        }
        calisiyor = false
    }

    private func toplulugaGonder(bitki: String) {
        guard let goruntu else { return }
        let ilk = bulgular.first
        Gonderim.paylasilan.vakaEkle(
            goruntu: goruntu,
            modelTahmini: ilk?.turkce,
            modelGuven: ilk?.guven,
            bitki: bitki)
        gonderildi = true
    }
}

// MARK: - Ürün seçici (gönderim öncesi zorunlu)
struct UrunSecici: View {
    let secildi: (String?) -> Void
    static let urunler: [(String, String)] = [
        ("Domates", "🍅"), ("Patates", "🥔"), ("Üzüm", "🍇"), ("Elma", "🍎"),
        ("Biber", "🌶️"), ("Mısır", "🌽"), ("Kabak", "🎃"), ("Salatalık", "🥒"),
        ("Çilek", "🍓"), ("Kiraz", "🍒"), ("Şeftali", "🍑"), ("Buğday", "🌾"),
        ("Turunçgil", "🍊"), ("Diğer", "🌿"),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                Text("Bu fotoğraf hangi ürüne ait?")
                    .font(.headline).padding(.top, 6)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 12)], spacing: 12) {
                    ForEach(Self.urunler, id: \.0) { ad, simge in
                        Button {
                            secildi(ad)
                        } label: {
                            VStack(spacing: 6) {
                                Text(simge).font(.system(size: 38))
                                Text(ad).font(.subheadline).bold().foregroundStyle(.primary)
                            }
                            .frame(maxWidth: .infinity, minHeight: 92)
                            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Ürün Seç")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Vazgeç") { secildi(nil) }
                }
            }
        }
        .tint(.green)
    }
}

// MARK: - Bulgu detayı (hastalık bilgisi + tedavi)
struct BulguDetay: View {
    let bulgu: Bulgu
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let bilgi = Rehber.bilgi[bulgu.sinif] {
                        BilgiKarti(bilgi: bilgi)
                    } else {
                        Text(bulgu.turkce).font(.title3).bold()
                        Text("Bu sınıf için ayrıntılı rehber henüz eklenmedi.")
                            .foregroundStyle(.secondary)
                    }
                }
                .padding()
            }
            .navigationTitle("Teşhis: %\(Int(bulgu.guven * 100)) güven")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Kapat") { dismiss() }
                }
            }
        }
        .presentationDetents([.large, .medium])
    }
}

struct BilgiKarti: View {
    let bilgi: HastalikBilgi

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(bilgi.baslik).font(.title3).bold()
            VStack(alignment: .leading, spacing: 6) {
                Label("Belirtiler", systemImage: "eye").font(.headline)
                Text(bilgi.belirtiler)
            }
            VStack(alignment: .leading, spacing: 6) {
                Label("Ne yapmalı?", systemImage: "cross.case").font(.headline)
                Text(bilgi.mucadele)
            }
            Text(Rehber.uyari)
                .font(.caption).foregroundStyle(.secondary)
                .padding(10)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 8))
        }
    }
}

// MARK: - Rehber sekmesi
struct RehberView: View {
    private var gruplar: [(String, [(String, HastalikBilgi)])] {
        // Aynı hastalık, taban (PlantDoc) ve PlantWild sınıflarında farklı anahtarla olabilir; başlığa göre teke indir
        var gorulen = Set<String>()
        let tum = Rehber.bilgi.sorted { $0.key < $1.key }
            .filter { gorulen.insert($0.value.baslik).inserted }
            .map { ($0.key, $0.value) }
        let bitkiAdi: (String) -> String = { $0.split(separator: "—").first.map(String.init)?
            .trimmingCharacters(in: .whitespaces) ?? $0 }
        let grup = Dictionary(grouping: tum) { bitkiAdi($0.1.baslik) }
        return grup.map { ($0.key, $0.value.sorted { $0.1.baslik < $1.1.baslik }) }
            .sorted { $0.0 < $1.0 }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(gruplar, id: \.0) { bitki, girisler in
                    Section(bitki) {
                        ForEach(girisler, id: \.0) { _, bilgi in
                            NavigationLink {
                                ScrollView { BilgiKarti(bilgi: bilgi).padding() }
                                    .navigationBarTitleDisplayMode(.inline)
                            } label: {
                                Text(bilgi.baslik.split(separator: "—").dropFirst()
                                    .joined(separator: "—").trimmingCharacters(in: .whitespaces))
                            }
                        }
                    }
                }
            }
            .navigationTitle("Hastalık Rehberi")
        }
    }
}

// MARK: - Görüntü + kutular, kamera
struct GoruntuVeKutular: View {
    let goruntu: UIImage
    let bulgular: [Bulgu]

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                Color(red: 0.06, green: 0.11, blue: 0.08)
                Image(uiImage: goruntu)
                    .resizable().scaledToFit()
                    .frame(width: geo.size.width, height: geo.size.height)
                ForEach(bulgular) { b in
                    let r = donustur(b.kutu, icinde: geo.size)
                    Rectangle()
                        .stroke(b.hastalik ? Color.orange : Color.green, lineWidth: 2)
                        .frame(width: r.width, height: r.height)
                        .offset(x: r.minX, y: r.minY)
                }
            }
        }
        .frame(height: 300)
    }

    // Fotoğraf kırpılmadan (scaledToFit) gösterilir; kutular aynı ölçek/kaydırmayla eşlenir.
    private func donustur(_ kutu: CGRect, icinde alan: CGSize) -> CGRect {
        let gw = goruntu.size.width, gh = goruntu.size.height
        let olcek = min(alan.width / gw, alan.height / gh)
        let cw = gw * olcek, ch = gh * olcek
        let dx = (alan.width - cw) / 2, dy = (alan.height - ch) / 2
        return CGRect(x: kutu.minX * cw + dx,
                      y: (1 - kutu.maxY) * ch + dy,
                      width: kutu.width * cw,
                      height: kutu.height * ch)
    }
}

struct KameraView: UIViewControllerRepresentable {
    let tamamlandi: (UIImage?) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let vc = UIImagePickerController()
        vc.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
        vc.delegate = context.coordinator
        return vc
    }
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    func makeCoordinator() -> Koordinator { Koordinator(tamamlandi: tamamlandi) }

    final class Koordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let tamamlandi: (UIImage?) -> Void
        init(tamamlandi: @escaping (UIImage?) -> Void) { self.tamamlandi = tamamlandi }
        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            tamamlandi(info[.originalImage] as? UIImage)
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { tamamlandi(nil) }
    }
}
