import Foundation
import IOKit

/// Intel Macs (fork zufolo441/cablepeek). They have no IOPort, so the ports come from the XHCI root ports.
/// Kept in its own file so that Hardware.swift carries only the calls and upstream changes merge cleanly.
extension Hardware {
    /// Intel Macs report only the USB generation ("Device Speed"), not UsbLinkSpeed.
    static func deviceSpeed(_ v: Any?) -> Double? {
        guard let i = (v as? NSNumber)?.intValue else { return nil }
        return [1.5e6, 1.2e7, 4.8e8, 5e9, 1e10, 2e10][safe: i]
    }

    /// Device name: some devices (a USB 2 stick on a Mac mini 2014) report an empty product name, so empty counts as
    /// missing and the vendor name is tried next. nil = no name at all (the caller shows "USB device").
    static func deviceName(_ e: io_registry_entry_t) -> String? {
        for key in ["USB Product Name", "kUSBProductString", "USB Vendor Name", "kUSBVendorString"] {
            if let s = (prop(e, key) as? String)?.trimmingCharacters(in: .whitespaces), !s.isEmpty { return s }
        }
        return nil
    }

    /// Physical position of the USB-C ports on Intel Macs, in locationID order. Only verified models.
    static let intelLocations: [String: [String]] = [
        "MacBook10,1": ["left"],   // 12" MacBook 2017, single port (verified 26.12.2026)
    ]

    static var model: String {
        var size = 0; sysctlbyname("hw.model", nil, &size, nil, 0)
        var raw = [CChar](repeating: 0, count: max(size, 1)); sysctlbyname("hw.model", &raw, &size, nil, 0)
        return String(cString: raw)
    }

    /// Which Intel Macs have USB-C, by model family and first number (MacBook 2015, MacBook Pro 2016, MacBook Air 2018,
    /// iMac 2017, iMac Pro, Mac mini 2018, Mac Pro 2019 and later). Laptops have only USB-C ports; desktops also USB-A.
    enum USBC { case none, only, mixed }
    static func usbC(_ model: String) -> USBC {
        let family = String(model.prefix { $0.isLetter })
        let major = Int(model.dropFirst(family.count).prefix { $0.isNumber }) ?? 0
        switch family {
        case "MacBook": return major >= 8 ? .only : .none
        case "MacBookPro": return major >= 13 ? .only : .none
        case "MacBookAir": return major >= 8 ? .only : .none
        case "iMac": return major >= 18 ? .mixed : .none
        case "iMacPro": return .mixed
        case "Macmini": return major >= 8 ? .mixed : .none
        case "MacPro": return major >= 7 ? .mixed : .none
        default: return .none
        }
    }

    /// Ports from the XHCI root ports. Each connector has a USB 2 (HS) and a USB 3 (SS) port with no link between them
    /// in the registry; per controller and kind, the n-th HS port is paired with the n-th SS port.
    /// UsbConnector (ACPI _UPC): 0 = USB 2 type A, 3 = USB 3 type A, 8–10 = type C, 255 = internal.
    /// MacBook10,1 reports 3 for its USB-C port and Macmini7,1 (no USB-C) 3 for its USB-A ports, so 0 and 3 are read
    /// by model: USB-C on laptops that have only USB-C, USB-A otherwise (unverified on desktops that have both).
    /// Returns root-port locationID -> port number; USB-C ports come first, USB-A ports get usbA = 1, 2, …
    static func intelPorts(_ ports: inout [Int: PortState]) -> [UInt32: Int] {
        let kind = usbC(model)
        // key: (bus, isUSBA)
        var hs: [Int: [UInt32]] = [:], ss: [Int: [UInt32]] = [:]
        each("AppleUSBHostPort") { e in
            guard let c = (prop(e, "UsbConnector") as? NSNumber)?.intValue, [0, 3, 8, 9, 10].contains(c),
                  let l = (prop(e, "locationID") as? NSNumber)?.uint32Value else { return }
            let isA = c < 8 && kind != .only
            let key = Int(l >> 24) << 1 | (isA ? 1 : 0)
            if IOObjectConformsTo(e, "AppleUSB30XHCIPort") != 0 { ss[key, default: []].append(l) } else { hs[key, default: []].append(l) }
        }
        let places = intelLocations[model] ?? []
        var map: [UInt32: Int] = [:], n = 0, a = 0
        // USB-C first (even keys), then USB-A (odd keys), each by controller.
        for key in Set(hs.keys).union(ss.keys).sorted(by: { ($0 & 1, $0) < ($1 & 1, $1) }) {
            let s = (ss[key] ?? []).sorted(), h = (hs[key] ?? []).sorted()
            for i in 0..<max(s.count, h.count) {
                n += 1
                var p = PortState(number: n)
                if key & 1 == 1 { a += 1; p.usbA = a } else { p.location = places[safe: n - 1] ?? "" }
                ports[n] = p
                if let l = s[safe: i] { map[l] = n }
                if let l = h[safe: i] { map[l] = n }
            }
        }
        return map
    }

    /// After the devices are assigned: a port is in use when a device hangs on it, and a new session ID of the device
    /// on the port means it was replugged. A Mac whose only port is USB-C can have a connected adapter only there.
    static func intelFinish(_ ports: inout [Int: PortState], sessions: [Int: [String]]) {
        for (n, p) in ports where !p.devices.isEmpty {
            ports[n]?.active = true
            ports[n]?.uuid = (sessions[n] ?? []).sorted().joined(separator: ",")
        }
        if ports.count == 1, let (n, p) = ports.first, p.usbA == nil, !p.active, adapter() != nil {
            ports[n]?.active = true; ports[n]?.uuid = "power"
        }
    }
}

extension Array { subscript(safe i: Int) -> Element? { indices.contains(i) ? self[i] : nil } }
