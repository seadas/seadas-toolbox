# Installing SeaDAS on macOS

Last updated: December 8, 2026 (SeaDAS 12.1.0)

SeaDAS for macOS comes as a disk image (.dmg) that installs SeaDAS.app in your Applications folder. The installer is signed by NASA and notarized by Apple, so macOS opens it without security workarounds. SeaDAS includes its own Java, so you don't need to install anything else to view data. The processing tools (OCSSW) need a few more components; see [Install the processing tools (OCSSW)](#install-the-processing-tools-ocssw).

## Requirements

| Item | Requirement |
| --- | --- |
| Mac | Apple silicon (M1 or later). Intel Macs aren't supported. |
| macOS | 12 Monterey or later. |
| Disk space | About 1 GB for the download and 1.2 GB for SeaDAS. OCSSW (processing tools) needs more, depending on the missions you install. |
| Administrator password | Only to install for all users in /Applications. Installing only for yourself needs none. |
| Python 3 and `requests` | Only for OCSSW. SeaDAS offers to install them when you install OCSSW. |
| Homebrew packages and XQuartz | Only for OCSSW: Homebrew's `gcc`, `openssl@3` and `zstd`, and XQuartz (see [Other components](#other-components)). |
| NASA Earthdata Login | Only for OCSSW processing and Earthdata downloads. A free account, saved in a `.netrc` file (see [Earthdata Login](#earthdata-login)). |

To check your Mac, choose Apple menu > About This Mac: Chip shows Apple M1, M2 or later.

## Install SeaDAS

1. Download `seadas_<version>_mac_aarch64_installer.dmg` from the SeaDAS download page: [download link].
2. Double-click the .dmg in your Downloads folder. A window opens with **Install SeaDAS**.
3. Double-click **Install SeaDAS**. macOS asks: “‘Install SeaDAS’ is an app downloaded from the Internet. Are you sure you want to open it?” Click **Open**.
4. Read the welcome page and accept the license.
5. Choose where to install SeaDAS:
    - **For all users**: installs in /Applications. If your account can't write there, macOS asks for an administrator name and password.
    - **Only for me**: installs in the Applications folder in your home folder (~/Applications). No password needed. Choose this if you don't have administrator rights.
6. If you have an older SeaDAS in the SeaDAS folder in your home folder, the same page offers to remove its program files. See [Upgrading from an older SeaDAS](#upgrading-from-an-older-seadas).
7. Click **Next** to install. Copying takes a minute or two.
8. When the last page says “SeaDAS is installed”, click **Done**, then eject the disk image (drag it to the Trash, or click the eject button next to it in Finder).

You can delete the .dmg after installing.

## Start SeaDAS

Open **SeaDAS** from Launchpad, or from the Applications folder you installed it in. To keep it in the Dock, right-click its Dock icon while it runs and choose Options > Keep in Dock.

If you installed only for yourself, SeaDAS is in ~/Applications, not /Applications. Launchpad and Spotlight find it in both places.

## Upgrading from an older SeaDAS

Install the new version the same way; you don't need to uninstall first. Quit SeaDAS before you start the installer.

- **An older SeaDAS.app** in the same Applications folder is replaced.
- **An older install in the SeaDAS folder in your home folder** (~/SeaDAS, used by SeaDAS 12.0.0 and earlier): if you tick the option to remove it, the installer removes its program files only. Your OCSSW folder (~/SeaDAS/ocssw) and any of your own files there are kept, and the new SeaDAS uses the same OCSSW.
- **Your settings and preferences** in ~/.seadas are kept. The installer clears only its module cache (~/.seadas/var/cache), so the new version starts cleanly.

To keep several versions, move or rename SeaDAS.app after installing, for example to `SeaDAS 12.1.app`; the next install leaves it alone. All versions share the settings in ~/.seadas.

## Install the processing tools (OCSSW)

SeaDAS opens and displays data without OCSSW. To process data (for example with l2gen), install OCSSW from within SeaDAS: choose **SeaDAS-Toolbox > Install/Update SeaDAS Processors**, pick the missions you need, and click **Run**.

The current OCSSW (V2026.7) runs on macOS 11 and later. An older OCSSW you installed may need a newer macOS: for example, V2026.5 was built for macOS 26 Tahoe. If your macOS is older than an installed OCSSW was built for, SeaDAS warns you once before running a processor, and you can choose **Continue Anyway**. If the processors fail, install the current OCSSW, update macOS, or run OCSSW in Docker: install Docker Desktop, then choose **SeaDAS-Toolbox > SeaDAS Processor Location** and select Docker. OCSSW in Docker runs more slowly on a Mac.

OCSSW needs Python 3 with the `requests` library. A new Mac doesn't have them, so the first time you choose Install/Update SeaDAS Processors, SeaDAS checks and offers to install what's missing:

1. **Apple's Command Line Tools**, which provide Python 3. Click **Install** in SeaDAS, then click **Install** in Apple's window that opens. The download takes several minutes; SeaDAS waits and continues when it's done.
2. **The `requests` library.** Click **Install**. SeaDAS installs it for your account only, so no administrator password is needed.

Then the OCSSW installer opens as usual. If you already have Python 3 with `requests` (for example from Homebrew or conda), SeaDAS skips these steps.

- The default location is ~/SeaDAS/ocssw. If you used OCSSW with an older SeaDAS, the new SeaDAS finds it there.
- OCSSW needs internet access to download its files, and again when processing to fetch ancillary data. These downloads use your Earthdata Login: set it up before you process data (see [Earthdata Login](#earthdata-login)).
- To install the Python parts yourself instead, run `xcode-select --install` in Terminal, wait for it to finish, then run `python3 -m pip install --user requests`.

### Other components

The OCSSW programs also use a few libraries that aren't part of macOS or OCSSW. Install them once, before you process data:

1. **Homebrew**, if you don't have it: follow the instructions at [brew.sh](https://brew.sh). It needs an administrator password.
2. **The Homebrew packages.** In Terminal, run:

   ```
   brew install gcc openssl@3 zstd
   ```

3. **XQuartz**: download and install it from [xquartz.org](https://www.xquartz.org/). l2gen needs it.

OCSSW looks for the Homebrew packages in /opt/homebrew, where Homebrew installs them on Apple silicon Macs.

## Earthdata Login

The processors download ancillary data (such as the attitude and ephemeris files modis_GEO needs, and the weather and ozone data l2gen needs) with your NASA Earthdata Login. They read it from a file named `.netrc` in your home folder. Logging in to a NASA website in Safari doesn't set this up.

1. Create a free account at [urs.earthdata.nasa.gov](https://urs.earthdata.nasa.gov) if you don't have one.
2. Open Terminal (in Applications > Utilities) and run:

   ```
   touch ~/.netrc && chmod 600 ~/.netrc && open -e ~/.netrc
   ```

   This creates the file, makes it readable only by you, and opens it in TextEdit.
3. Type one line, with your own user name and password, then save and close the file:

   ```
   machine urs.earthdata.nasa.gov login YOUR_USERNAME password YOUR_PASSWORD
   ```

When you change your Earthdata password, change it in this file too.

## Use your own Java (optional)

SeaDAS.app includes its own Java (21.0.13.1), so most users never need this. To run SeaDAS on another Java 21 or later instead, for example a JDK you keep up to date yourself:

1. Quit SeaDAS.
2. Find the Java folder: in Terminal, `/usr/libexec/java_home -V` lists the installed Javas. Use the folder that contains `bin/java`, for example `/Library/Java/JavaVirtualMachines/temurin-21.jdk/Contents/Home`.
3. Create the file `~/.seadas/etc/seadas.conf` (and the `etc` folder, if it isn't there) with this line, using your folder:

   ```
   jdkhome="/Library/Java/JavaVirtualMachines/temurin-21.jdk/Contents/Home"
   ```

4. Start SeaDAS. **SeaDAS-Toolbox > Software & System Info** shows the Java it runs on.

Use Java 21.0.13.1 or later: older Java 21 releases have a security flaw (CVE-2026-114938). To go back to the Java in SeaDAS.app, delete the line.

## Change SeaDAS's memory or other settings (optional)

SeaDAS.app can use up to 12 GB of memory. Its own settings file, `SeaDAS.app/Contents/app/etc/seadas.conf`, is read-only: SeaDAS.app is signed, and changing a file inside it would break the signature. Put your changes in `~/.seadas/etc/seadas.conf` instead, the same file as in [Use your own Java](#use-your-own-java-optional). SeaDAS reads it after its own settings file, and a line in it replaces the line of the same name.

To change the memory limit:

1. Quit SeaDAS with ⌘Q. Closing its window doesn't quit it, and opening it again then just brings back the running SeaDAS with its old settings.
2. In Terminal, copy the `default_options` line into your settings file (use `~/Applications/SeaDAS.app` if you installed SeaDAS only for yourself). If the file already has a `default_options` line, skip this step and edit that line.

   ```
   mkdir -p ~/.seadas/etc
   grep '^default_options' /Applications/SeaDAS.app/Contents/app/etc/seadas.conf >> ~/.seadas/etc/seadas.conf
   ```

3. Open `~/.seadas/etc/seadas.conf` in a text editor (for example `open -e ~/.seadas/etc/seadas.conf`) and change only `-J-Xmx12G` in that line, for example to `-J-Xmx24G`. Keep the rest of the line: it replaces the whole original line, not just the part you changed.
4. Start SeaDAS. In **SeaDAS-Toolbox > Software & System Info**, the **Memory** line shows the limit in use, in MiB (24G is 24576 MiB), and a **VM Configuration (user, overrides the above)** line names your settings file.

If your change doesn't seem to take effect, look at `~/.seadas/var/log/seadas_launch.log`. It shows whether SeaDAS found your settings file (`user conf=`) and the options it started with (`default_options=`).

After you install a new SeaDAS version, delete the `default_options` line and copy it again, so you get the new version's settings.

## Uninstall SeaDAS

Quit SeaDAS, then drag **SeaDAS.app** from /Applications or ~/Applications to the Trash. Removing it from /Applications may ask for an administrator password.

Your data is kept, so a later reinstall picks it up. To remove it too, delete these folders:

| Folder | Holds |
| --- | --- |
| ~/SeaDAS/ocssw | OCSSW processing tools and their data |
| ~/.seadas | SeaDAS settings, preferences and cache |
| ~/Library/Logs/SeaDAS | Installer logs |

Folders starting with a dot are hidden in Finder: press Command-Shift-. (period) to show them.

## Troubleshooting

| Problem | What to do |
| --- | --- |
| “Apple could not verify … is free of malware” | This installer shouldn't show it. Check that you downloaded the .dmg from the SeaDAS download page, not an older copy, and report it to us. |
| “No administrator password was given, so SeaDAS wasn't installed” | The password prompt was cancelled. Run Install SeaDAS again and enter an administrator password, or choose **Only for me**. |
| “SeaDAS is running from … Quit SeaDAS and run the installer again” | Quit SeaDAS (SeaDAS menu > Quit SeaDAS), then run Install SeaDAS again. |
| macOS asks to allow Install SeaDAS to update or delete other apps (App Management) | Click **Allow**, or allow it in System Settings > Privacy & Security > App Management. It's needed to replace an older SeaDAS.app. [To be confirmed in testing.] |
| macOS asks whether SeaDAS may access files in your Downloads (or Desktop, Documents) folder | Click **Allow**. macOS asks once per folder, the first time SeaDAS opens a file there. If you clicked Don't Allow, turn SeaDAS on in System Settings > Privacy & Security > Files & Folders. |
| SeaDAS doesn't appear in Launchpad | Open it from ~/Applications or /Applications in Finder. |
| SeaDAS warns that the processors were built for a newer macOS | Choose **Continue Anyway**; the processors often still work. If one fails, update macOS, or run OCSSW in Docker (see [Install the processing tools (OCSSW)](#install-the-processing-tools-ocssw)). |
| A processor fails with `Library not loaded: /opt/homebrew/opt/...` (for example `libgfortran.5.dylib` or `libssl.3.dylib`) | Install the Homebrew packages: `brew install gcc openssl@3 zstd` (see [Other components](#other-components)). |
| A processor fails with `Library not loaded: /opt/X11/lib/...` | Install XQuartz from [xquartz.org](https://www.xquartz.org/). |
| A processor fails with “Authentication Failure” or “Failed to identify/retrieve attitude/ephemeris” | Your Earthdata Login is missing or out of date. Check ~/.netrc (see [Earthdata Login](#earthdata-login)). |

When you ask for help, include these logs:

- Installer: ~/Library/Logs/SeaDAS/install.log and ~/Library/Logs/SeaDAS/installer.log
- SeaDAS: ~/.seadas/var/log/messages.log

Ask on the [Earthdata Forum](https://forum.earthdata.nasa.gov/).
