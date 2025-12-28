import PackagePlugin
import Foundation

@main 
struct GenerateWebGPUPlugin: BuildToolPlugin {
    func createBuildCommands(context: PluginContext, target: Target) throws -> [Command] {
        // let dawnJsonPath: Path
        
        // if let dawnJsonEnv = ProcessInfo.processInfo.environment["DAWN_JSON"] {
        //     dawnJsonPath = Path(dawnJsonEnv)
        // } else {
        //     dawnJsonPath = Path("/usr/local/share/dawn/dawn.json")
        // }

        let dependencies: [TargetDependency] = target.dependencies

        print("Creating build commands for GenerateWebGPUPlugin")
        print("Dependencies", dependencies)
        let dawnLib = dependencies.first(where: {
			if case let .target(target) = $0 { return target.name == "DawnLib" } else { return false }
		})
		guard case let .target(target) = dawnLib else {
			fatalError("\(target.name) does not depend on DawnLib")
		}
        let directoryURL = target.directoryURL
		let dawnJsonPath = directoryURL.appending(path: "dawn.json")

        let workingDirectoryURL = context.pluginWorkDirectoryURL
        let generateTool = try context.tool(named: "generate-webgpu")

        let outputFiles = [
            workingDirectoryURL.appending(path: "Enums.swift"),
            workingDirectoryURL.appending(path: "OptionSets.swift"),
            workingDirectoryURL.appending(path: "Structs.swift"),
            workingDirectoryURL.appending(path: "Classes.swift"),
            workingDirectoryURL.appending(path: "Functions.swift"),
            workingDirectoryURL.appending(path: "FunctionTypes.swift"),
            workingDirectoryURL.appending(path: "Callbacks.swift"),
            workingDirectoryURL.appending(path: "CallbackInfo.swift"),
        ]
        
        return [
            .buildCommand(
                displayName: "Generating WebGPU",
                executable: generateTool.url,
                arguments: [
                    "--dawn-json",
                    dawnJsonPath.path(),
                    "--output-dir",
                    workingDirectoryURL.path()
                ],
                environment: [:],
                inputFiles: [dawnJsonPath],
                outputFiles: outputFiles
            )
        ]
    }
}
