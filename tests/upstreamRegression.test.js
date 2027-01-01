const test = require("node:test");
const assert = require("node:assert/strict");

const { loadWpkg, DictionaryStub } = require("./harness.js");
const { xml } = require("./xmlstub.js");

function fileCheck(wpkg, condition, value) {
	return wpkg.checkCondition(xml("check", {
		type: "file",
		condition: condition,
		path: "%APP%\\app.exe",
		value: value,
	}));
}

test("file size checks accept a reference file as well as a numeric size", function () {
	const wpkg = loadWpkg({ environment: { APP: "C:\\Apps", REF: "C:\\Build" } });
	const sizes = new Map([
		["C:\\Apps\\app.exe", 2048],
		["C:\\Build\\app.exe", 2048],
		["C:\\Build\\other.exe", 4096],
	]);
	wpkg.getFileSize = (path) => sizes.get(path);

	assert.equal(fileCheck(wpkg, "sizeequals", "2048"), true);
	assert.equal(fileCheck(wpkg, "sizeequals", "@%REF%\\app.exe"), true);
	assert.equal(fileCheck(wpkg, "sizeequals", "@%REF%\\other.exe"), false);
});

test("file version checks compare with the version read from a reference file", function () {
	const wpkg = loadWpkg({ environment: { APP: "C:\\Apps", REF: "C:\\Build" } });
	const versions = new Map([
		["C:\\Apps\\app.exe", "2.10.0"],
		["C:\\Build\\app.exe", "2.9.0"],
	]);
	wpkg.getFileVersion = (path) => versions.get(path);

	assert.equal(fileCheck(wpkg, "versiongreaterthan", "@%REF%\\app.exe"), true);
	assert.equal(fileCheck(wpkg, "versionequalto", "@%REF%\\app.exe"), false);
	assert.equal(fileCheck(wpkg, "versiongreaterthan", "@%REF%\\missing.exe"), false);
});

test("package variables expand earlier definitions and restore the process environment", function () {
	const original = { SHARE: "C:\\store", TOOLS: "C:\\old-tools" };
	const environment = { ...original };
	const wpkg = loadWpkg({ environment: environment });
	wpkg.getHostInformation = () => new DictionaryStub();
	// The COM Environment collection uses JScript-only indexed assignments.
	wpkg.getEnv = () => ({ ...environment });
	wpkg.setEnv = (key, value) => {
		environment[key] = wpkg.ActiveXObject("WScript.Shell").ExpandEnvironmentStrings(value);
	};
	wpkg.loadEnv = (previous) => {
		for (const key of Object.keys(environment)) {
			delete environment[key];
		}
		Object.assign(environment, previous);
	};
	const pkg = xml("package", { id: "utility", name: "Utility" }, [
		xml("variable", { name: "TOOLS", value: "%SHARE%\\tools" }),
		xml("variable", { name: "RUN", value: "%TOOLS%\\run.cmd" }),
	]);

	const variables = wpkg.getPackageVariables(pkg);

	assert.equal(variables[0].Item("TOOLS"), "C:\\store\\tools");
	assert.equal(variables[1].Item("RUN"), "C:\\store\\tools\\run.cmd");
	assert.ok(wpkg.logMessages.some((message) => message.includes(
		"Got variable 'RUN' of value '%TOOLS%\\run.cmd' ('C:\\store\\tools\\run.cmd')"
	)));
	assert.deepEqual(environment, original);
});

test("log initialization opens both the active log and the old log in Unicode", function () {
	const opened = [];
	const written = [];
	const removed = [];
	const lines = ["安装完成"];
	const file = { Close() {}, WriteLine: (line) => written.push(line) };
	const reader = {
		get AtEndOfStream() { return lines.length === 0; },
		ReadLine: () => lines.shift(),
		Close() {},
	};
	const fileSystem = {
		OpenTextFile(path, mode, create, format) {
			opened.push([path, mode, create, format]);
			return mode === 1 ? reader : file;
		},
		DeleteFile: (path) => removed.push(path),
	};
	const wpkg = loadWpkg({
		activeXObject: (name) => name === "Scripting.FileSystemObject" ? fileSystem : undefined,
	});
	wpkg.getHostname = () => "ws-042";
	wpkg.setLogfilePattern("wpkg.log");
	wpkg.setLogLevel(8);
	wpkg.setLogAppend(false);
	wpkg.log_file_path = "C:\\Temp";
	wpkg.initializeLog();
	wpkg.log_file_path = "C:\\Logs";
	wpkg.initializeLog();

	assert.deepEqual(opened, [
		["C:\\Temp\\wpkg.log", 2, true, -1],
		["C:\\Logs\\wpkg.log", 2, true, -1],
		["C:\\Temp\\wpkg.log", 1, true, -1],
	]);
	assert.deepEqual(written, ["安装完成"]);
	assert.deepEqual(removed, ["C:\\Temp\\wpkg.log"]);
});

test("initialization sets the registry running state unless disabled", function () {
	for (const disabled of [false, true]) {
		const writes = [];
		const shell = { RegWrite: (key, value) => writes.push([key, value]) };
		const wpkg = loadWpkg({
			activeXObject: (name) => name === "WScript.Shell" ? shell : undefined,
		});
		wpkg.initializeConfig = () => {};
		wpkg.parseArguments = () => {};
		wpkg.setNoRunningState(disabled);
		const stop = new Error("stop after running-state initialization");
		wpkg.getRebootCmd = () => { throw stop; };

		assert.throws(() => wpkg.initialize(), (error) => error === stop);
		assert.deepEqual(writes, disabled ? [] : [["HKLM\\Software\\WPKG\\running", "true"]]);
	}
});
