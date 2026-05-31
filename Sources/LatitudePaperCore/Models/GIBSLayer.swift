import Foundation

public enum GIBSLayer: String, CaseIterable, Identifiable, Sendable {
    case viirsSNPPTrueColor = "VIIRS_SNPP_CorrectedReflectance_TrueColor"
    case modisTerraTrueColor = "MODIS_Terra_CorrectedReflectance_TrueColor"
    case modisAquaTrueColor = "MODIS_Aqua_CorrectedReflectance_TrueColor"

    public var id: String {
        rawValue
    }

    public static func parse(_ rawValue: String) -> GIBSLayer? {
        allCases.first { $0.rawValue == rawValue }
    }
}
