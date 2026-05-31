import Darwin
import Foundation
import LatitudePaperCore

@main
struct LatitudePaperCLI {
    static func main() async {
        do {
            let options = try CLIOptions.parse(CommandLine.arguments)

            if options.showHelp {
                printHelp()
                return
            }

            guard let latitude = options.latitude else {
                printHelp()
                exit(EXIT_FAILURE)
            }

            let canvas = WallpaperCanvas.currentScreen()
            let settings = WallpaperSettings(
                latitude: latitude,
                tileCount: options.tileCount,
                requestedDate: options.date ?? Date(),
                fallbackDays: options.fallbackDays,
                layer: options.layer,
                canvas: canvas,
                layoutStyle: options.layoutStyle,
                outputURL: options.outputURL ?? WallpaperSettings.defaultOutputURL()
            )

            let pipeline = WallpaperPipeline()

            if options.shouldWatch {
                while true {
                    let result = try await pipeline.generateAndSet(settings: settings)
                    printResult(result, settings: settings, didSetWallpaper: true)
                    try await Task.sleep(nanoseconds: options.refreshIntervalNanoseconds)
                }
            } else {
                let result: WallpaperResult
                let didSetWallpaper = options.shouldSetWallpaper

                if didSetWallpaper {
                    result = try await pipeline.generateAndSet(settings: settings)
                } else {
                    result = try await pipeline.generate(settings: settings)
                }

                printResult(result, settings: settings, didSetWallpaper: didSetWallpaper)
            }
        } catch {
            fputs("LatitudePaper error: \(error.localizedDescription)\n", stderr)
            exit(EXIT_FAILURE)
        }
    }

    private static func printResult(
        _ result: WallpaperResult,
        settings: WallpaperSettings,
        didSetWallpaper: Bool
    ) {
        print("Generated wallpaper: \(result.outputURL.path)")
        print("Canvas: \(settings.canvas.width)x\(settings.canvas.height)")
        print("Tiles: \(result.tiles.count)")
        print("Layer: \(settings.layer.rawValue)")
        print("Dates: \(Set(result.tiles.map { DateFormatting.gibsDayString(from: $0.date) }).sorted().joined(separator: ", "))")

        if didSetWallpaper {
            print("Applied wallpaper to current desktop screen(s).")
        }
    }

    private static func printHelp() {
        print("""
        LatitudePaper

        Usage:
          swift run LatitudePaperCLI --latitude 31.23 [options]

        Options:
          --latitude <value>       Required. Latitude between -90 and 90.
          --tiles <count>          Number of longitude samples. Default: 8.
          --date <yyyy-mm-dd>      Requested NASA GIBS day. Default: today.
          --fallback-days <count>  Try older days if imagery is unavailable. Default: 3.
          --layer <name>           NASA GIBS layer. Default: VIIRS_SNPP_CorrectedReflectance_TrueColor.
          --layout <grid|horizontal>
          --output <path>          Output wallpaper path.
          --set                    Apply the generated image as desktop wallpaper.
          --watch                  Keep refreshing and applying the wallpaper.
          --refresh-minutes <n>    Refresh interval for --watch. Default: 5.
          --help

        Example:
          swift run LatitudePaperCLI --latitude 31.23 --tiles 8 --watch
        """)
    }
}

private struct CLIOptions {
    var latitude: Double?
    var tileCount = 8
    var date: Date?
    var fallbackDays = 3
    var layer: GIBSLayer = .viirsSNPPTrueColor
    var layoutStyle: WallpaperLayoutStyle = .grid
    var outputURL: URL?
    var shouldSetWallpaper = false
    var shouldWatch = false
    var refreshMinutes = 5
    var showHelp = false

    var refreshIntervalNanoseconds: UInt64 {
        UInt64(max(5, refreshMinutes) * 60) * 1_000_000_000
    }

    static func parse(_ arguments: [String]) throws -> CLIOptions {
        var options = CLIOptions()
        var index = 1

        while index < arguments.count {
            let argument = arguments[index]

            switch argument {
            case "--latitude":
                options.latitude = Double(try value(after: argument, in: arguments, at: &index))
            case "--tiles":
                options.tileCount = Int(try value(after: argument, in: arguments, at: &index)) ?? options.tileCount
            case "--date":
                let rawValue = try value(after: argument, in: arguments, at: &index)
                options.date = DateFormatting.parseGIBSDay(rawValue)
            case "--fallback-days":
                options.fallbackDays = Int(try value(after: argument, in: arguments, at: &index)) ?? options.fallbackDays
            case "--layer":
                let rawValue = try value(after: argument, in: arguments, at: &index)
                options.layer = GIBSLayer.parse(rawValue) ?? options.layer
            case "--layout":
                let rawValue = try value(after: argument, in: arguments, at: &index)
                options.layoutStyle = WallpaperLayoutStyle(rawValue: rawValue) ?? options.layoutStyle
            case "--output":
                let rawValue = try value(after: argument, in: arguments, at: &index)
                options.outputURL = URL(fileURLWithPath: rawValue)
            case "--set":
                options.shouldSetWallpaper = true
            case "--watch":
                options.shouldWatch = true
                options.shouldSetWallpaper = true
            case "--refresh-minutes":
                options.refreshMinutes = Int(try value(after: argument, in: arguments, at: &index)) ?? options.refreshMinutes
            case "--help", "-h":
                options.showHelp = true
            default:
                throw CLIParseError.unknownArgument(argument)
            }

            index += 1
        }

        return options
    }

    private static func value(after argument: String, in arguments: [String], at index: inout Int) throws -> String {
        let valueIndex = index + 1
        guard valueIndex < arguments.count else {
            throw CLIParseError.missingValue(argument)
        }
        index = valueIndex
        return arguments[valueIndex]
    }
}

private enum CLIParseError: LocalizedError {
    case missingValue(String)
    case unknownArgument(String)

    var errorDescription: String? {
        switch self {
        case .missingValue(let argument):
            return "Missing value after \(argument)."
        case .unknownArgument(let argument):
            return "Unknown argument \(argument)."
        }
    }
}
