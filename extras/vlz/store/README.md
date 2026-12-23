# VLZ in the Microsoft Store

VLZ goes to the Store as MSIX, one package for x64 and one for ARM64. The Store signs MSIX itself; an `.exe` listing would
need every DLL signed with a bought certificate (policy 10.2.9).

## Rules this has to follow

Checked on 2026-12-23 against Store Policies 7.20 and App Developer Agreement 8.11.

| Rule | What VLZ does |
|---|---|
| Paid open source apps are allowed; the price must not be "irrationally high" (10.8.7) | Owner sets the price |
| GPL: buyers get the complete source and may share the app | Each release has `VLZ-<version>-source.tar` (`scripts/source-bundle.sh`). Publish it before the Store build goes live, and keep it up |
| GPL: no further restrictions. Microsoft's default terms forbid copying and sharing | **Paste `../licenses/LICENSE-VLZ.txt` into Partner Center's licence terms field.** Left empty, the default terms apply (agreement 5(i)) |
| Built program is GPLv3, because live555 is LGPLv3+ | `COPYING-GPLv3.txt` and `LICENSE-VLZ.txt` ship in the app |
| VideoLAN's trademarks: not in the name, icon or as an endorsement | Say "based on VLC, not affiliated with VideoLAN" once in the description, never in the title |
| Win32 apps need a privacy policy (10.5.1) | `PRIVACY.md` |
| DVD decryption (DMCA 1201 in the US) | `libdvdcss` isn't built in; `make-msix.ps1` refuses a build that has it |

**Not solved by a licence:** H.264, HEVC and AAC are patented in some countries, and the GPL grants no rights to other
people's patents. Selling makes that matter more. Ask a lawyer before selling, or limit the markets.

## Steps

1. Partner Center: register, reserve the name, then copy the values on **Product identity** into the GitHub repository variables
   `STORE_IDENTITY_NAME`, `STORE_PUBLISHER` and `STORE_PUBLISHER_NAME`.
2. Run **Release (Windows)**. It makes `VLZ-<version>-windows-<arch>.msix` for both. A tag also publishes the source file.
3. New submission: upload both `.msix` files, set the price, paste the licence terms and the privacy policy link.
4. `runFullTrust` needs a reason: "Desktop (Win32) media player; it needs full trust to run."
