// Fetches live weather for a fixed campus coordinate via Open-Meteo (HTTPS JSON, no API key).

import Foundation

enum CampusWeatherService {
    private static let campusLatitude = 52.954
    private static let campusLongitude = -1.154

    private struct APIResponse: Decodable {
        struct Current: Decodable {
            let temperature: Double
            let windspeed: Double
            let weathercode: Int
        }

        let current_weather: Current
    }

    /// Short line for the Home screen; nil if the network call fails (offline / timeout).
    static func campusSummary() async -> String? {
        var components = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
        components.queryItems = [
            URLQueryItem(name: "latitude", value: String(campusLatitude)),
            URLQueryItem(name: "longitude", value: String(campusLongitude)),
            URLQueryItem(name: "current_weather", value: "true"),
        ]
        guard let url = components.url else { return nil }
        var request = URLRequest(url: url)
        request.timeoutInterval = 12

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200 ... 299).contains(http.statusCode) else {
                return nil
            }
            let decoded = try JSONDecoder().decode(APIResponse.self, from: data)
            let t = decoded.current_weather.temperature
            let w = decoded.current_weather.windspeed
            return String(format: "Campus area: %.0f°C, wind %.0f km/h (Open-Meteo)", t, w)
        } catch {
            return nil
        }
    }
}
