import os, json, plistlib, subprocess, pathlib, base64, re, zipfile, shutil
root=pathlib.Path(__file__).parent
config=json.loads((root/'project.json').read_text(encoding='utf-8'))
name=str(config['name']).strip()[:60]
bundle=config['bundle']
assert name and re.fullmatch(r'[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+',bundle)
assert config['kind'] in ['notes','tasks','counter','info']
assert re.fullmatch(r'#[0-9A-Fa-f]{6}',config['color'])
out=root/'output'; shutil.rmtree(out,ignore_errors=True)
app=out/'Payload'/'StudioApp.app'; app.mkdir(parents=True)
sdk=subprocess.check_output(['xcrun','--sdk','iphoneos','--show-sdk-path'],text=True).strip()
subprocess.run(['xcrun','--sdk','iphoneos','swiftc','-parse-as-library','-target','arm64-apple-ios16.0','-sdk',sdk,'-O',str(root/'App.swift'),'-o',str(app/'StudioApp')],check=True)
plist={'CFBundleExecutable':'StudioApp','CFBundleIdentifier':bundle,'CFBundleName':name,'CFBundleDisplayName':name,'CFBundlePackageType':'APPL','CFBundleShortVersionString':'1.0','CFBundleVersion':'1','MinimumOSVersion':'16.0','CFBundleSupportedPlatforms':['iPhoneOS'],'LSRequiresIPhoneOS':True,'UIDeviceFamily':[1,2],'UILaunchScreen':{},'CFBundleInfoDictionaryVersion':'6.0'}
if config.get('icon'):
    raw=base64.b64decode(config['icon'],validate=True)
    assert raw.startswith(b'\x89PNG\r\n\x1a\n') and len(raw)<2_000_000
    (app/'AppIcon@3x.png').write_bytes(raw)
    plist['CFBundleIcons']={'CFBundlePrimaryIcon':{'CFBundleIconFiles':['AppIcon'],'UIPrerenderedIcon':False}}
(app/'Info.plist').write_bytes(plistlib.dumps(plist))
(app/'project.json').write_text(json.dumps({k:v for k,v in config.items() if k!='icon'},ensure_ascii=False),encoding='utf-8')
with zipfile.ZipFile(out/'StudioApp-unsigned.ipa','w',zipfile.ZIP_DEFLATED) as z:
    for f in app.iterdir(): z.write(f,f.relative_to(out))
print('IPA:',out/'StudioApp-unsigned.ipa')
