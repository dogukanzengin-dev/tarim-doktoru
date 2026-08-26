import Foundation
import UIKit
import CoreLocation
import Network

// Bilinmeyen/şüpheli vakaların sunucuya gönderimi.
// Çevrimdışıysa kuyruğa yazılır; uygulama her öne geldiğinde kuyruk denenir.
final class Gonderim: NSObject, ObservableObject, CLLocationManagerDelegate {
    static let paylasilan = Gonderim()
    static let sunucu = URL(string: "https://tarim.spectua.com")!

    @Published var bekleyen = 0
    private let konum = CLLocationManager()
    private var konumBekleyen: ((CLLocation?) -> Void)?

    private var kuyrukDizini: URL {
        let d = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("gonderim-kuyrugu", isDirectory: true)
        try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
        return d
    }

    private let agIzleyici = NWPathMonitor()

    override init() {
        super.init()
        konum.delegate = self
        sayiGuncelle()
        // İnternet geri geldiğinde bekleyen kuyruğu kendiliğinden gönder
        agIzleyici.pathUpdateHandler = { [weak self] yol in
            if yol.status == .satisfied {
                DispatchQueue.main.async { self?.kuyruguDene() }
            }
        }
        agIzleyici.start(queue: DispatchQueue.global(qos: .utility))
    }

    // Konum al (izin yoksa iste; alınamazsa nil ile devam)
    func konumIste(_ bitti: @escaping (CLLocation?) -> Void) {
        konumBekleyen = bitti
        switch konum.authorizationStatus {
        case .notDetermined: konum.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways: konum.requestLocation()
        default: bitti(nil); konumBekleyen = nil
        }
    }

    func locationManagerDidChangeAuthorization(_ m: CLLocationManager) {
        if m.authorizationStatus == .authorizedWhenInUse || m.authorizationStatus == .authorizedAlways {
            if konumBekleyen != nil { m.requestLocation() }
        } else if m.authorizationStatus != .notDetermined {
            konumBekleyen?(nil); konumBekleyen = nil
        }
    }
    func locationManager(_ m: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        konumBekleyen?(locations.first); konumBekleyen = nil
    }
    func locationManager(_ m: CLLocationManager, didFailWithError error: Error) {
        konumBekleyen?(nil); konumBekleyen = nil
    }

    struct Kayit: Codable {
        var foto: String        // kuyruk dizinindeki jpg adı
        var enlem: Double?
        var boylam: Double?
        var il: String?
        var bitki: String?
        var modelTahmini: String?
        var modelGuven: Double?
        var vakaUuid: String?   // sunucuya idempotent gönderim için (eski kuyruk kayıtlarında yok)
    }

    // Vakayı kuyruğa ekle ve hemen göndermeyi dene
    func vakaEkle(goruntu: UIImage, modelTahmini: String?, modelGuven: Double?, bitki: String?) {
        konumIste { [weak self] loc in
            guard let self else { return }
            let isim = UUID().uuidString + ".jpg"
            guard let veri = goruntu.jpegData(compressionQuality: 0.85) else { return }
            try? veri.write(to: self.kuyrukDizini.appendingPathComponent(isim))
            var kayit = Kayit(foto: isim, enlem: loc?.coordinate.latitude,
                              boylam: loc?.coordinate.longitude, il: nil, bitki: bitki,
                              modelTahmini: modelTahmini, modelGuven: modelGuven,
                              vakaUuid: UUID().uuidString)
            let kaydet: () -> Void = {
                let meta = self.kuyrukDizini.appendingPathComponent(isim + ".json")
                try? JSONEncoder().encode(kayit).write(to: meta)
                self.sayiGuncelle()
                self.kuyruguDene()
            }
            if let loc {
                CLGeocoder().reverseGeocodeLocation(loc) { yerler, _ in
                    kayit.il = yerler?.first?.administrativeArea
                    kaydet()
                }
            } else { kaydet() }
        }
    }

    func sayiGuncelle() {
        let n = ((try? FileManager.default.contentsOfDirectory(atPath: kuyrukDizini.path)) ?? [])
            .filter { $0.hasSuffix(".json") }.count
        DispatchQueue.main.async { self.bekleyen = n }
    }

    // Eşzamanlı iki boşaltmanın aynı kayıtları iki kez göndermesini engeller
    // (ağ geri geldiğinde ve uygulama öne geldiğinde aynı anda tetiklenebiliyordu).
    private var bosaltmaDevamEdiyor = false

    // Kuyruktaki her kaydı sırayla göndermeyi dene; başaranı sil
    func kuyruguDene() {
        guard !bosaltmaDevamEdiyor else { return }
        let dosyalar = ((try? FileManager.default.contentsOfDirectory(atPath: kuyrukDizini.path)) ?? [])
            .filter { $0.hasSuffix(".json") }
        guard !dosyalar.isEmpty else { return }
        bosaltmaDevamEdiyor = true
        let grup = DispatchGroup()
        for meta in dosyalar {
            let metaURL = kuyrukDizini.appendingPathComponent(meta)
            guard let kayit = try? JSONDecoder().decode(Kayit.self, from: Data(contentsOf: metaURL)),
                  let foto = try? Data(contentsOf: kuyrukDizini.appendingPathComponent(kayit.foto))
            else { try? FileManager.default.removeItem(at: metaURL); continue }
            grup.enter()
            gonder(kayit: kayit, foto: foto) { basarili in
                if basarili {
                    try? FileManager.default.removeItem(at: metaURL)
                    try? FileManager.default.removeItem(at: self.kuyrukDizini.appendingPathComponent(kayit.foto))
                    self.sayiGuncelle()
                }
                grup.leave()
            }
        }
        grup.notify(queue: .main) { [weak self] in self?.bosaltmaDevamEdiyor = false }
    }

    private func gonder(kayit: Kayit, foto: Data, bitti: @escaping (Bool) -> Void) {
        var istek = URLRequest(url: Self.sunucu.appendingPathComponent("api/vaka"))
        istek.httpMethod = "POST"
        let sinir = "----TarimDoktoru\(UUID().uuidString)"
        istek.setValue("multipart/form-data; boundary=\(sinir)", forHTTPHeaderField: "Content-Type")
        var g = Data()
        func alan(_ ad: String, _ deger: String?) {
            guard let deger else { return }
            g.append("--\(sinir)\r\nContent-Disposition: form-data; name=\"\(ad)\"\r\n\r\n\(deger)\r\n".data(using: .utf8)!)
        }
        alan("enlem", kayit.enlem.map { String($0) })
        alan("boylam", kayit.boylam.map { String($0) })
        alan("il", kayit.il)
        alan("bitki", kayit.bitki)
        alan("model_tahmini", kayit.modelTahmini)
        alan("model_guven", kayit.modelGuven.map { String($0) })
        alan("vaka_uuid", kayit.vakaUuid)
        g.append("--\(sinir)\r\nContent-Disposition: form-data; name=\"foto\"; filename=\"yaprak.jpg\"\r\nContent-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        g.append(foto)
        g.append("\r\n--\(sinir)--\r\n".data(using: .utf8)!)
        istek.httpBody = g
        URLSession.shared.dataTask(with: istek) { _, yanit, _ in
            let kod = (yanit as? HTTPURLResponse)?.statusCode ?? 0
            DispatchQueue.main.async { bitti(kod == 200) }
        }.resume()
    }
}
