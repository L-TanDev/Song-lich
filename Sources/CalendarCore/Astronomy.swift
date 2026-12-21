import Foundation

/// Independent implementation of the astronomical equations in Meeus,
/// Astronomical Algorithms (2nd ed.), chapters 25 and 49. Numerical coefficients
/// are mathematical data. See SOURCES.md for the calendar rules and delta-T model.
enum Astronomy {
    private static func sinDegrees(_ x: Double) -> Double { sin(x * .pi / 180) }
    private static func normalized(_ x: Double) -> Double { x - 360 * floor(x / 360) }

    /// Julian date in UT of the kth new moon relative to January 2000.
    static func newMoonUT(lunation k: Int) -> Double {
        let n = Double(k), t = n / 1236.85
        let t2 = t * t, t3 = t2 * t, t4 = t3 * t
        let eccentricity = 1 - 0.002516 * t - 0.0000074 * t2
        let sun = 2.5534 + 29.10535670 * n - 0.0000014 * t2 - 0.00000011 * t3
        let moon = 201.5643 + 385.81693528 * n + 0.0107582 * t2 + 0.00001238 * t3 - 0.000000058 * t4
        let latitude = 160.7108 + 390.67050284 * n - 0.0016118 * t2 - 0.00000227 * t3 + 0.000000011 * t4
        let node = 124.7746 - 1.56375580 * n + 0.0020672 * t2 + 0.00000215 * t3
        // coefficient, solar anomaly multiplier, lunar anomaly multiplier,
        // latitude argument multiplier, node multiplier, eccentricity power.
        let terms: [(Double, Int, Int, Int, Int, Int)] = [
            (-0.40720,0,1,0,0,0), (0.17241,1,0,0,0,1), (0.01608,0,2,0,0,0),
            (0.01039,0,0,2,0,0), (0.00739,-1,1,0,0,1), (-0.00514,1,1,0,0,1),
            (0.00208,2,0,0,0,2), (-0.00111,0,1,-2,0,0), (-0.00057,0,1,2,0,0),
            (0.00056,1,2,0,0,1), (-0.00042,0,3,0,0,0), (0.00042,1,0,2,0,1),
            (0.00038,1,0,-2,0,1), (-0.00024,-1,2,0,0,1), (-0.00017,0,0,0,1,0),
            (-0.00007,2,1,0,0,0), (0.00004,0,2,-2,0,0), (0.00004,3,0,0,0,0),
            (0.00003,1,1,-2,0,0), (0.00003,0,2,2,0,0), (-0.00003,1,1,2,0,0),
            (0.00003,-1,1,2,0,0), (-0.00002,-1,1,-2,0,0), (-0.00002,1,3,0,0,0),
            (0.00002,0,4,0,0,0)
        ]
        var correction = 0.0
        for (coefficient, a, b, c, d, power) in terms {
            let angle = Double(a) * sun + Double(b) * moon + Double(c) * latitude + Double(d) * node
            correction += coefficient * pow(eccentricity, Double(power)) * sinDegrees(angle)
        }
        let planetary: [(Double, Double)] = [
            (0.000325,299.77 + 0.107408*n - 0.009173*t2), (0.000165,251.88 + 0.016321*n),
            (0.000164,251.83 + 26.651886*n), (0.000126,349.42 + 36.412478*n),
            (0.000110,84.66 + 18.206239*n), (0.000062,141.74 + 53.303771*n),
            (0.000060,207.14 + 2.453732*n), (0.000056,154.84 + 7.306860*n),
            (0.000047,34.52 + 27.261239*n), (0.000042,207.19 + 0.121824*n),
            (0.000040,291.34 + 1.844379*n), (0.000037,161.72 + 24.198154*n),
            (0.000035,239.56 + 25.513099*n), (0.000023,331.55 + 3.592518*n)
        ]
        for (coefficient, angle) in planetary { correction += coefficient * sinDegrees(angle) }
        let terrestrialJD = 2451550.09765 + 29.530588853*n + 0.0001337*t2 - 0.000000150*t3 + 0.00000000073*t4 + correction
        let approximateYear = 2000 + (terrestrialJD - 2451545) / 365.2425
        return terrestrialJD - deltaT(year: approximateYear) / 86400
    }

    static func newMoonDay(lunation: Int) -> Int {
        Int(floor(newMoonUT(lunation: lunation) + 0.5 + 7.0 / 24))
    }

    /// Apparent solar longitude in degrees, including the TT correction.
    static func solarLongitude(ut: Double) -> Double {
        let year = 2000 + (ut - 2451545) / 365.2425
        let t = (ut + deltaT(year: year) / 86400 - 2451545) / 36525
        let meanLongitude = 280.46646 + 36000.76983*t + 0.0003032*t*t
        let anomaly = 357.52911 + 35999.05029*t - 0.0001537*t*t
        let equation = (1.914602 - 0.004817*t - 0.000014*t*t) * sinDegrees(anomaly)
            + (0.019993 - 0.000101*t) * sinDegrees(2*anomaly)
            + 0.000289 * sinDegrees(3*anomaly)
        return normalized(meanLongitude + equation - 0.00569 - 0.00478 * sinDegrees(125.04 - 1934.136*t))
    }

    static func principalTermAtStart(of dayNumber: Int) -> Int {
        Int(floor(solarLongitude(ut: Double(dayNumber) - 0.5 - 7.0 / 24) / 30))
    }

    /// Find the lunation whose Vietnamese civil month contains the solstice day.
    static func winterMonthLunation(year: Int) -> Int {
        var lo = Double(CivilDate(year: year, month: 12, day: 15).dayNumber) - 0.5
        var hi = lo + 12
        for _ in 0..<42 {
            let mid = (lo + hi) / 2
            if solarLongitude(ut: mid) < 270 { lo = mid } else { hi = mid }
        }
        let solsticeDay = Int(floor((lo + hi) / 2 + 0.5 + 7.0 / 24))
        var k = Int(floor((Double(solsticeDay) - 2451550.1) / 29.530588853))
        while newMoonDay(lunation: k) > solsticeDay { k -= 1 }
        while newMoonDay(lunation: k + 1) <= solsticeDay { k += 1 }
        return k
    }

    /// Espenak/Meeus polynomial estimates, seconds (1860...2150).
    private static func deltaT(year y: Double) -> Double {
        switch y {
        case ..<1900:
            let t = y - 1860
            return 7.62 + 0.5737*t - 0.251754*t*t + 0.01680668*pow(t,3) - 0.0004473624*pow(t,4) + pow(t,5)/233174
        case ..<1920:
            let t = y - 1900
            return -2.79 + 1.494119*t - 0.0598939*t*t + 0.0061966*pow(t,3) - 0.000197*pow(t,4)
        case ..<1941:
            let t = y - 1920
            return 21.20 + 0.84493*t - 0.076100*t*t + 0.0020936*pow(t,3)
        case ..<1961:
            let t = y - 1950
            return 29.07 + 0.407*t - t*t/233 + pow(t,3)/2547
        case ..<1986:
            let t = y - 1975
            return 45.45 + 1.067*t - t*t/260 - pow(t,3)/718
        case ..<2005:
            let t = y - 2000
            return 63.86 + 0.3345*t - 0.060374*t*t + 0.0017275*pow(t,3) + 0.000651814*pow(t,4) + 0.00002373599*pow(t,5)
        case ..<2050:
            let t = y - 2000
            return 62.92 + 0.32217*t + 0.005589*t*t
        default: return -20 + 32*pow((y-1820)/100,2) - 0.5628*(2150-y)
        }
    }
}
