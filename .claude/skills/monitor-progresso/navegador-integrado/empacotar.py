#!/usr/bin/env python3
"""Gera o .vsix da extensão sem npm/vsce. Uso: python3 -I empacotar.py SAIDA.vsix"""
import json, sys, zipfile
from pathlib import Path

d = Path(__file__).parent
p = json.loads((d / "package.json").read_text())
manifesto = f"""<?xml version="1.0" encoding="utf-8"?>
<PackageManifest Version="2.0.0" xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011">
 <Metadata>
  <Identity Language="en-US" Id="{p['name']}" Version="{p['version']}" Publisher="{p['publisher']}"/>
  <DisplayName>{p['displayName']}</DisplayName>
  <Description xml:space="preserve">{p['description']}</Description>
  <Properties><Property Id="Microsoft.VisualStudio.Code.Engine" Value="{p['engines']['vscode']}"/></Properties>
 </Metadata>
 <Installation><InstallationTarget Id="Microsoft.VisualStudio.Code"/></Installation>
 <Dependencies/>
 <Assets><Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json" Addressable="true"/></Assets>
</PackageManifest>
"""
tipos = """<?xml version="1.0" encoding="utf-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
<Default Extension=".json" ContentType="application/json"/><Default Extension=".js" ContentType="application/javascript"/><Default Extension=".vsixmanifest" ContentType="text/xml"/>
</Types>
"""
with zipfile.ZipFile(sys.argv[1], "w", zipfile.ZIP_DEFLATED) as z:
    z.writestr("[Content_Types].xml", tipos)
    z.writestr("extension.vsixmanifest", manifesto)
    for f in ("package.json", "extension.js"):
        z.write(d / f, f"extension/{f}")
print(sys.argv[1])
