#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Generate a clean, Xcode-compatible project.pbxproj for the iOS demo.

Run this script after adding/removing Swift files, then open IOSDemo.xcodeproj.
"""
import hashlib
from pathlib import Path

ROOT = Path(__file__).parent
PROJ = ROOT / "IOSDemo.xcodeproj"
if not PROJ.exists():
    PROJ.mkdir()


def oid(key):
    return hashlib.md5(key.encode("utf-8")).hexdigest()[:24].upper()


APP_SOURCES = [
    "IOSDemo/IOSDemoApp.swift",
    "IOSDemo/ContentView.swift",
    "IOSDemo/Core/Router.swift",
    "IOSDemo/Core/Store.swift",
    "IOSDemo/Core/APIClient.swift",
    "IOSDemo/Core/LocalStore.swift",
    "IOSDemo/Core/AppTheme.swift",
    "IOSDemo/Core/AppRouter.swift",
    "IOSDemo/Core/DependencyContainer.swift",
    "IOSDemo/Core/KeychainStore.swift",
    "IOSDemo/Core/BackoffCalculator.swift",
    "IOSDemo/Core/InspirationStore.swift",
    "IOSDemo/Features/LayoutDemoView.swift",
    "IOSDemo/Features/StateDemoView.swift",
    "IOSDemo/Features/ListNavDemoView.swift",
    "IOSDemo/Features/FormDemoView.swift",
    "IOSDemo/Features/LifecycleDemoView.swift",
    "IOSDemo/Features/ConfigDemoView.swift",
    "IOSDemo/Features/NetworkDemoView.swift",
    "IOSDemo/Features/StorageDemoView.swift",
    "IOSDemo/Features/SwiftDataPreview.swift",
    "IOSDemo/Features/ConcurrencyDemoView.swift",
    "IOSDemo/Features/CombineDemoView.swift",
    "IOSDemo/Features/UIKitBridgeDemoView.swift",
    "IOSDemo/Features/AnimationDemoView.swift",
    "IOSDemo/Features/CustomDrawingDemoView.swift",
    "IOSDemo/Features/ArchitectureDemoView.swift",
    "IOSDemo/Features/NavigationDemoView.swift",
    "IOSDemo/Features/DesignSystemDemoView.swift",
    "IOSDemo/Features/PerformanceDemoView.swift",
    "IOSDemo/Features/MemoryDemoView.swift",
    "IOSDemo/Features/MonitoringDemoView.swift",
    "IOSDemo/Features/MediaDemoView.swift",
    "IOSDemo/Features/CameraFilterDemoView.swift",
    "IOSDemo/Features/NotificationDemoView.swift",
    "IOSDemo/Features/SecurityDemoView.swift",
    "IOSDemo/Features/RealtimeDemoView.swift",
    "IOSDemo/Features/SystemEntryDemoView.swift",
    "IOSDemo/Features/ReleaseCheckDemoView.swift",
    "IOSDemo/Features/ProjectPracticeDemoView.swift",
]
TEST_SOURCES = ["IOSDemoTests/IOSDemoTests.swift"]
APP_RESOURCES = ["IOSDemo/Assets.xcassets"]
INFO_PLIST = "IOSDemo/Info.plist"

APP_TARGET = oid("target:IOSDemo")
TEST_TARGET = oid("target:IOSDemoTests")
PROJECT = oid("project:IOSDemo")
MAIN_GROUP = oid("group:main")
PRODUCT_GROUP = oid("group:products")
APP_GROUP = oid("group:IOSDemo")
CORE_GROUP = oid("group:Core")
FEATURES_GROUP = oid("group:Features")
TESTS_GROUP = oid("group:IOSDemoTests")
APP_PRODUCT = oid("product:IOSDemo.app")
TEST_PRODUCT = oid("product:IOSDemoTests.xctest")
APP_SOURCES_PHASE = oid("phase:sources:app")
APP_RESOURCES_PHASE = oid("phase:resources:app")
APP_FRAMEWORKS_PHASE = oid("phase:frameworks:app")
TEST_SOURCES_PHASE = oid("phase:sources:test")
TEST_FRAMEWORKS_PHASE = oid("phase:frameworks:test")
TEST_RESOURCES_PHASE = oid("phase:resources:test")
PROXY = oid("proxy:app")
DEPENDENCY = oid("dependency:app")
APP_CFG_LIST = oid("cfglist:app")
TEST_CFG_LIST = oid("cfglist:test")
PROJ_CFG_LIST = oid("cfglist:project")
APP_DEBUG = oid("cfg:app:debug")
APP_RELEASE = oid("cfg:app:release")
TEST_DEBUG = oid("cfg:test:debug")
TEST_RELEASE = oid("cfg:test:release")
PROJ_DEBUG = oid("cfg:proj:debug")
PROJ_RELEASE = oid("cfg:proj:release")

lines = []
def emit(s=""):
    lines.append(s)

file_lines = {}


def add_file(path, ftype=None, explicit_type=None):
    ref = oid(f"file:{path}")
    name = path.split("/")[-1]
    if ftype is None:
        ftype = "sourcecode.swift" if path.endswith(".swift") else "file.path"
    line = f'\t\t{ref} /* {name} */ = {{isa = PBXFileReference; lastKnownFileType = {ftype}; path = "{name}"; sourceTree = "<group>"; }};'
    if explicit_type:
        line = f'\t\t{ref} /* {name} */ = {{isa = PBXFileReference; explicitFileType = {explicit_type}; includeInIndex = 0; path = "{name}"; sourceTree = BUILT_PRODUCTS_DIR; }};'
    file_lines[path] = line
    return ref


def add_build_file(path, phase_comment):
    ref = add_file(path, "folder.assetcatalog" if path.endswith(".xcassets") else None,
                   "wrapper.application" if path.endswith(".app") else
                   "wrapper.cfbundle" if path.endswith(".xctest") else None)
    bf = oid(f"bf:{phase_comment}:{path}")
    name = path.split("/")[-1]
    emit(f'\t\t{bf} /* {name} in {phase_comment} */ = {{isa = PBXBuildFile; fileRef = {ref} /* {name} */; }};')
    return bf, ref


emit("// !$*UTF8*$!")
emit("{")
emit("\tarchiveVersion = 1;")
emit("\tclasses = {")
emit("\t};")
emit("\tobjectVersion = 56;")
emit("\tobjects = {")

emit("")
emit("/* Begin PBXBuildFile section */")
app_src_bfs = [add_build_file(p, "Sources")[0] for p in APP_SOURCES]
test_src_bfs = [add_build_file(p, "Sources")[0] for p in TEST_SOURCES]
app_res_bfs = [add_build_file(p, "Resources")[0] for p in APP_RESOURCES]
emit("/* End PBXBuildFile section */")

emit("")
emit("/* Begin PBXContainerItemProxy section */")
emit(f"\t\t{PROXY} /* PBXContainerItemProxy */ = {{")
emit("\t\t\tisa = PBXContainerItemProxy;")
emit(f"\t\t\tcontainerPortal = {PROJECT} /* Project object */;")
emit("\t\t\tproxyType = 1;")
emit(f"\t\t\tremoteGlobalIDString = {APP_TARGET};")
emit('\t\t\tremoteInfo = IOSDemo;')
emit("\t\t};")
emit("/* End PBXContainerItemProxy section */")

emit("")
emit("/* Begin PBXFileReference section */")
for p in APP_SOURCES + TEST_SOURCES + APP_RESOURCES:
    add_file(p, "folder.assetcatalog" if p.endswith(".xcassets") else None)
add_file(INFO_PLIST, "text.plist.xml")
add_file("IOSDemo.app", explicit_type="wrapper.application")
add_file("IOSDemoTests.xctest", explicit_type="wrapper.cfbundle")
for line in file_lines.values():
    emit(line)
emit("/* End PBXFileReference section */")

emit("")
emit("/* Begin PBXFrameworksBuildPhase section */")
for phase, comment in [(APP_FRAMEWORKS_PHASE, "Frameworks"), (TEST_FRAMEWORKS_PHASE, "Frameworks")]:
    emit(f"\t\t{phase} /* {comment} */ = {{")
    emit("\t\t\tisa = PBXFrameworksBuildPhase;")
    emit("\t\t\tbuildActionMask = 2147483647;")
    emit("\t\t\tfiles = (")
    emit("\t\t\t);")
    emit("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
    emit("\t\t};")
emit("/* End PBXFrameworksBuildPhase section */")

emit("")
emit("/* Begin PBXGroup section */")
emit(f"\t\t{MAIN_GROUP} = {{")
emit("\t\t\tisa = PBXGroup;")
emit("\t\t\tchildren = (")
emit(f"\t\t\t\t{APP_GROUP} /* IOSDemo */,")
emit(f"\t\t\t\t{TESTS_GROUP} /* IOSDemoTests */,")
emit(f"\t\t\t\t{PRODUCT_GROUP} /* Products */,")
emit("\t\t\t);")
emit('\t\t\tsourceTree = "<group>";')
emit("\t\t};")
emit(f"\t\t{PRODUCT_GROUP} /* Products */ = {{")
emit("\t\t\tisa = PBXGroup;")
emit("\t\t\tchildren = (")
emit(f"\t\t\t\t{oid('file:IOSDemo.app')} /* IOSDemo.app */,")
emit(f"\t\t\t\t{oid('file:IOSDemoTests.xctest')} /* IOSDemoTests.xctest */,")
emit("\t\t\t);")
emit('\t\t\tname = Products;')
emit('\t\t\tsourceTree = "<group>";')
emit("\t\t};")
emit(f"\t\t{APP_GROUP} /* IOSDemo */ = {{")
emit("\t\t\tisa = PBXGroup;")
emit("\t\t\tchildren = (")
emit(f"\t\t\t\t{oid('file:IOSDemo/IOSDemoApp.swift')} /* IOSDemoApp.swift */,")
emit(f"\t\t\t\t{oid('file:IOSDemo/ContentView.swift')} /* ContentView.swift */,")
emit(f"\t\t\t\t{CORE_GROUP} /* Core */,")
emit(f"\t\t\t\t{FEATURES_GROUP} /* Features */,")
emit(f"\t\t\t\t{oid('file:IOSDemo/Assets.xcassets')} /* Assets.xcassets */,")
emit(f"\t\t\t\t{oid('file:IOSDemo/Info.plist')} /* Info.plist */,")
emit("\t\t\t);")
emit('\t\t\tpath = IOSDemo;')
emit('\t\t\tsourceTree = "<group>";')
emit("\t\t};")
emit(f"\t\t{CORE_GROUP} /* Core */ = {{")
emit("\t\t\tisa = PBXGroup;")
emit("\t\t\tchildren = (")
for p in APP_SOURCES:
    if p.startswith("IOSDemo/Core/"):
        emit(f"\t\t\t\t{oid('file:'+p)} /* {p.split('/')[-1]} */,")
emit("\t\t\t);")
emit('\t\t\tpath = Core;')
emit('\t\t\tsourceTree = "<group>";')
emit("\t\t};")
emit(f"\t\t{FEATURES_GROUP} /* Features */ = {{")
emit("\t\t\tisa = PBXGroup;")
emit("\t\t\tchildren = (")
for p in APP_SOURCES:
    if p.startswith("IOSDemo/Features/"):
        emit(f"\t\t\t\t{oid('file:'+p)} /* {p.split('/')[-1]} */,")
emit("\t\t\t);")
emit('\t\t\tpath = Features;')
emit('\t\t\tsourceTree = "<group>";')
emit("\t\t};")
emit(f"\t\t{TESTS_GROUP} /* IOSDemoTests */ = {{")
emit("\t\t\tisa = PBXGroup;")
emit("\t\t\tchildren = (")
for p in TEST_SOURCES:
    emit(f"\t\t\t\t{oid('file:'+p)} /* {p.split('/')[-1]} */,")
emit("\t\t\t);")
emit('\t\t\tpath = IOSDemoTests;')
emit('\t\t\tsourceTree = "<group>";')
emit("\t\t};")
emit("/* End PBXGroup section */")

emit("")
emit("/* Begin PBXNativeTarget section */")
emit(f"\t\t{APP_TARGET} /* IOSDemo */ = {{")
emit("\t\t\tisa = PBXNativeTarget;")
emit(f"\t\t\tbuildConfigurationList = {APP_CFG_LIST} /* Build configuration list for PBXNativeTarget \"IOSDemo\" */;")
emit("\t\t\tbuildPhases = (")
emit(f"\t\t\t\t{APP_SOURCES_PHASE} /* Sources */,")
emit(f"\t\t\t\t{APP_FRAMEWORKS_PHASE} /* Frameworks */,")
emit(f"\t\t\t\t{APP_RESOURCES_PHASE} /* Resources */,")
emit("\t\t\t);")
emit("\t\t\tbuildRules = (")
emit("\t\t\t);")
emit("\t\t\tdependencies = (")
emit("\t\t\t);")
emit('\t\t\tname = IOSDemo;')
emit('\t\t\tproductName = IOSDemo;')
emit(f"\t\t\tproductReference = {oid('file:IOSDemo.app')} /* IOSDemo.app */;")
emit('\t\t\tproductType = "com.apple.product-type.application";')
emit("\t\t};")
emit(f"\t\t{TEST_TARGET} /* IOSDemoTests */ = {{")
emit("\t\t\tisa = PBXNativeTarget;")
emit(f"\t\t\tbuildConfigurationList = {TEST_CFG_LIST} /* Build configuration list for PBXNativeTarget \"IOSDemoTests\" */;")
emit("\t\t\tbuildPhases = (")
emit(f"\t\t\t\t{TEST_SOURCES_PHASE} /* Sources */,")
emit(f"\t\t\t\t{TEST_FRAMEWORKS_PHASE} /* Frameworks */,")
emit(f"\t\t\t\t{TEST_RESOURCES_PHASE} /* Resources */,")
emit("\t\t\t);")
emit("\t\t\tbuildRules = (")
emit("\t\t\t);")
emit("\t\t\tdependencies = (")
emit(f"\t\t\t\t{DEPENDENCY} /* PBXTargetDependency */,")
emit("\t\t\t);")
emit('\t\t\tname = IOSDemoTests;')
emit('\t\t\tproductName = IOSDemoTests;')
emit(f"\t\t\tproductReference = {oid('file:IOSDemoTests.xctest')} /* IOSDemoTests.xctest */;")
emit('\t\t\tproductType = "com.apple.product-type.bundle.unit-test";')
emit("\t\t};")
emit("/* End PBXNativeTarget section */")

emit("")
emit("/* Begin PBXProject section */")
emit(f"\t\t{PROJECT} /* Project object */ = {{")
emit("\t\t\tisa = PBXProject;")
emit("\t\t\tattributes = {")
emit("\t\t\t\tBuildIndependentTargetsInParallel = 1;")
emit("\t\t\t\tLastUpgradeCheck = 1430;")
emit("\t\t\t\tTargetAttributes = {")
emit(f"\t\t\t\t\t{APP_TARGET} = {{")
emit('\t\t\t\t\t\tCreatedOnToolsVersion = 14.2;')
emit("\t\t\t\t\t};")
emit(f"\t\t\t\t\t{TEST_TARGET} = {{")
emit('\t\t\t\t\t\tCreatedOnToolsVersion = 14.2;')
emit(f"\t\t\t\t\t\tTestTargetID = {APP_TARGET};")
emit("\t\t\t\t\t};")
emit("\t\t\t\t};")
emit("\t\t\t};")
emit(f"\t\t\tbuildConfigurationList = {PROJ_CFG_LIST} /* Build configuration list for PBXProject \"IOSDemo\" */;")
emit('\t\t\tcompatibilityVersion = "Xcode 14.0";')
emit("\t\t\tdevelopmentRegion = en;")
emit("\t\t\thasScannedForEncodings = 0;")
emit("\t\t\tknownRegions = (")
emit("\t\t\t\ten,")
emit("\t\t\t\tBase,")
emit("\t\t\t);")
emit(f"\t\t\tmainGroup = {MAIN_GROUP};")
emit(f"\t\t\tproductRefGroup = {PRODUCT_GROUP} /* Products */;")
emit('\t\t\tprojectDirPath = "";')
emit('\t\t\tprojectRoot = "";')
emit("\t\t\ttargets = (")
emit(f"\t\t\t\t{APP_TARGET} /* IOSDemo */,")
emit(f"\t\t\t\t{TEST_TARGET} /* IOSDemoTests */,")
emit("\t\t\t);")
emit("\t\t};")
emit("/* End PBXProject section */")

emit("")
emit("/* Begin PBXResourcesBuildPhase section */")
emit(f"\t\t{APP_RESOURCES_PHASE} /* Resources */ = {{")
emit("\t\t\tisa = PBXResourcesBuildPhase;")
emit("\t\t\tbuildActionMask = 2147483647;")
emit("\t\t\tfiles = (")
for bf in app_res_bfs:
    emit(f"\t\t\t\t{bf} /* Assets.xcassets in Resources */,")
emit("\t\t\t);")
emit("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
emit("\t\t};")
emit(f"\t\t{TEST_RESOURCES_PHASE} /* Resources */ = {{")
emit("\t\t\tisa = PBXResourcesBuildPhase;")
emit("\t\t\tbuildActionMask = 2147483647;")
emit("\t\t\tfiles = (")
emit("\t\t\t);")
emit("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
emit("\t\t};")
emit("/* End PBXResourcesBuildPhase section */")

emit("")
emit("/* Begin PBXSourcesBuildPhase section */")
emit(f"\t\t{APP_SOURCES_PHASE} /* Sources */ = {{")
emit("\t\t\tisa = PBXSourcesBuildPhase;")
emit("\t\t\tbuildActionMask = 2147483647;")
emit("\t\t\tfiles = (")
for bf in app_src_bfs:
    emit(f"\t\t\t\t{bf},")
emit("\t\t\t);")
emit("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
emit("\t\t};")
emit(f"\t\t{TEST_SOURCES_PHASE} /* Sources */ = {{")
emit("\t\t\tisa = PBXSourcesBuildPhase;")
emit("\t\t\tbuildActionMask = 2147483647;")
emit("\t\t\tfiles = (")
for bf in test_src_bfs:
    emit(f"\t\t\t\t{bf},")
emit("\t\t\t);")
emit("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
emit("\t\t};")
emit("/* End PBXSourcesBuildPhase section */")

emit("")
emit("/* Begin PBXTargetDependency section */")
emit(f"\t\t{DEPENDENCY} /* PBXTargetDependency */ = {{")
emit("\t\t\tisa = PBXTargetDependency;")
emit(f"\t\t\ttarget = {APP_TARGET} /* IOSDemo */;")
emit(f"\t\t\ttargetProxy = {PROXY} /* PBXContainerItemProxy */;")
emit("\t\t};")
emit("/* End PBXTargetDependency section */")

emit("")
emit("/* Begin XCBuildConfiguration section */")


def config_block(cid, name, settings):
    emit(f"\t\t{cid} /* {name} */ = {{")
    emit("\t\t\tisa = XCBuildConfiguration;")
    emit("\t\t\tbuildSettings = {")
    for k, v in settings:
        emit(f"\t\t\t\t{k} = {v};")
    emit("\t\t\t};")
    emit(f"\t\t\tname = {name};")
    emit("\t\t};")


common_proj = [
    ("ALWAYS_SEARCH_USER_PATHS", "NO"),
    ("CLANG_ENABLE_MODULES", "YES"),
    ("CLANG_ENABLE_OBJC_ARC", "YES"),
    ("IPHONEOS_DEPLOYMENT_TARGET", "16.0"),
    ("SDKROOT", "iphoneos"),
    ("SWIFT_VERSION", "5.0"),
    ("ENABLE_TESTABILITY", "YES"),
]
config_block(PROJ_DEBUG, "Debug", common_proj + [("ONLY_ACTIVE_ARCH", "YES")])
config_block(PROJ_RELEASE, "Release", common_proj)

common_app = [
    ("CODE_SIGNING_ALLOWED", "NO"),
    ("CODE_SIGN_STYLE", "Manual"),
    ("GENERATE_INFOPLIST_FILE", "NO"),
    ("INFOPLIST_FILE", "IOSDemo/Info.plist"),
    ("PRODUCT_BUNDLE_IDENTIFIER", "com.internetdevstation.iosdemo"),
    ('PRODUCT_NAME', '"$(TARGET_NAME)"'),
    ("SUPPORTED_PLATFORMS", '"iphoneos iphonesimulator"'),
    ("TARGETED_DEVICE_FAMILY", '"1,2"'),
    ("SWIFT_VERSION", "5.0"),
]
config_block(APP_DEBUG, "Debug", common_app + [("SWIFT_OPTIMIZATION_LEVEL", '"-Onone"')])
config_block(APP_RELEASE, "Release", common_app + [("SWIFT_COMPILATION_MODE", "wholemodule")])

common_test = [
    ("CODE_SIGNING_ALLOWED", "NO"),
    ("GENERATE_INFOPLIST_FILE", "YES"),
    ("PRODUCT_BUNDLE_IDENTIFIER", "com.internetdevstation.iosdemoTests"),
    ('PRODUCT_NAME', '"$(TARGET_NAME)"'),
    ("SWIFT_VERSION", "5.0"),
    ('BUNDLE_LOADER', '"$(TEST_HOST)"'),
    ('TEST_HOST', '"$(BUILT_PRODUCTS_DIR)/IOSDemo.app/$(BUNDLE_EXECUTABLE_FOLDER_PATH)/IOSDemo"'),
]
config_block(TEST_DEBUG, "Debug", common_test + [("SWIFT_OPTIMIZATION_LEVEL", '"-Onone"')])
config_block(TEST_RELEASE, "Release", common_test)
emit("/* End XCBuildConfiguration section */")

emit("")
emit("/* Begin XCConfigurationList section */")
for clist, cfgs, comment in [
    (PROJ_CFG_LIST, [PROJ_DEBUG, PROJ_RELEASE], 'PBXProject "IOSDemo"'),
    (APP_CFG_LIST, [APP_DEBUG, APP_RELEASE], 'PBXNativeTarget "IOSDemo"'),
    (TEST_CFG_LIST, [TEST_DEBUG, TEST_RELEASE], 'PBXNativeTarget "IOSDemoTests"'),
]:
    emit(f"\t\t{clist} /* Build configuration list for {comment} */ = {{")
    emit("\t\t\tisa = XCConfigurationList;")
    emit("\t\t\tbuildConfigurations = (")
    for c in cfgs:
        emit(f"\t\t\t\t{c} /* Debug */," if c in (PROJ_DEBUG, APP_DEBUG, TEST_DEBUG) else f"\t\t\t\t{c} /* Release */,")
    emit("\t\t\t);")
    emit("\t\t\tdefaultConfigurationIsVisible = 0;")
    emit("\t\t\tdefaultConfigurationName = Debug;")
    emit("\t\t};")
emit("/* End XCConfigurationList section */")

emit("\t};")
emit(f"\trootObject = {PROJECT} /* Project object */;")
emit("}")

out = PROJ / "project.pbxproj"
out.write_text("\n".join(lines) + "\n", encoding="utf-8")
print("[generated]", out)
