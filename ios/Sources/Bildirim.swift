import Foundation

// Topluluk içeriği için kötüye kullanım bildirim mekanizması
enum Bildirim {
    static let sebepler = ["bitki değil / alakasız", "uygunsuz içerik", "yanlış teşhis kesinleşmiş",
                           "kişisel bilgi içeriyor", "tekrar / kopya", "diğer"]

    static func gonder(vaka: String, sebep: String) {
        var istek = URLRequest(url: Gonderim.sunucu.appendingPathComponent("api/vaka/\(vaka)/bildir"))
        istek.httpMethod = "POST"
        istek.setValue("application/json", forHTTPHeaderField: "Content-Type")
        istek.httpBody = try? JSONSerialization.data(withJSONObject: ["sebep": sebep])
        URLSession.shared.dataTask(with: istek).resume()
    }
}
