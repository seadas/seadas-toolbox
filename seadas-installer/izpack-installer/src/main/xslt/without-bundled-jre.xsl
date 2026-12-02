<?xml version="1.0" encoding="UTF-8"?>
<!--
    Derives a "without bundled JRE" IzPack descriptor from a per-OS
    install-for-*.xml.  Applied by the 'nojre' profile in pom.xml; the result
    only ever exists in target/staging.

    The bundled and non-bundled installers differ only in the points below;
    everything else is copied through unchanged, so the two can never drift
    apart the way hand-maintained *-without-bundled-jre.xml copies did:

      1. the JRE pack (the one installing from packs/jre/) is dropped;
      2. a JDKPathPanel is added after the licence panel.  It skips itself when
         jdkPath already holds a valid JDK, otherwise asks for one.  IzPack's
         validity check requires bin/javac, so this needs a full JDK;
      3. jdkPath is preset, once, to the home of the JVM running the installer.
         IzPack 5.2.4's own guess is the *parent* of that home, which only
         worked when java.home was <jdk>/jre (Java 8 and older); on Java 9+ it
         never finds a JDK, so without this the panel always prompts;
      4. the launchers' jdkhome (substituted into etc/snap.conf and
         etc/seadas.conf) points at ${jdkPath}, the panel's result, instead of
         the bundled JRE.  The variable name is case-sensitive;
      5. JDKPathPanel.maxVersion is dropped, so any Java 21 or newer passes,
         and resources/nojre-langpack-eng.xml replaces IzPack's panel text,
         which assumed a maximum version and pointed at java.sun.com;
      6. a page after the JDK page warns when the chosen JDK is a Java 21 older
         than 21.0.13.1, which has the Base64 flaw CVE-2026-114938, like the
         Windows no-JRE installer's Select Java page.  jdkVersion is read from
         the JDK's release file (JAVA_VERSION="21.0.8"); the user can go on with
         Next or pick another JDK with Previous.  SeaDAS's conf files turn off
         the affected feature (-XX:-UseBASE64Intrinsics) either way.
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">

    <xsl:output method="xml" encoding="UTF-8"/>

    <!-- identity: copy everything, comments included -->
    <xsl:template match="@* | node()">
        <xsl:copy>
            <xsl:apply-templates select="@* | node()"/>
        </xsl:copy>
    </xsl:template>

    <!-- 1. no bundled JRE -->
    <xsl:template match="packs/pack[file[starts-with(@src, 'packs/jre/')]]"/>

    <!-- 2. ask for a JDK when the one running the installer does not qualify -->
    <xsl:template match="panels/panel[@classname = 'HTMLLicencePanel']">
        <xsl:copy-of select="."/>
        <xsl:text>&#10;        </xsl:text>
        <panel classname="JDKPathPanel" id="jdkpath"/>
        <xsl:text>&#10;        </xsl:text>
        <panel classname="HTMLInfoPanel" id="javaSecurity" condition="unpatchedJava21"/>
    </xsl:template>

    <!-- 3. offer the running JVM's home (checkonce: never overwrite the path
            the user chose), and 4. launch SeaDAS with the chosen JDK -->
    <xsl:template match="dynamicvariables/variable[@name = 'jdkhome']">
        <variable name="jdkPath" value="${{JAVA_HOME}}" checkonce="true"/>
        <xsl:text>&#10;        </xsl:text>
        <variable name="jdkhome" value="${{jdkPath}}"/>
        <xsl:text>&#10;        </xsl:text>
        <!-- 6. version of the chosen JDK: JAVA_VERSION="21.0.8" gives 21.0.8 -->
        <variable name="jdkVersion" file="${{jdkPath}}/release" type="options" key="JAVA_VERSION"
                  ignorefailure="true">
            <filters>
                <regex regexp="[^0-9]*([0-9][0-9.]*).*" select="\1"/>
            </filters>
        </variable>
    </xsl:template>

    <!-- 6. a Java 21 older than 21.0.13.1 (other major versions aren't checked) -->
    <xsl:template match="conditions">
        <xsl:copy>
            <xsl:apply-templates select="@* | node()"/>
            <condition type="compareversions" id="jdkIsJava21OrNewer">
                <arg1>${jdkVersion}</arg1>
                <arg2>21</arg2>
                <operator>geq</operator>
            </condition>
            <condition type="compareversions" id="jdkIsBeforeJava22">
                <arg1>${jdkVersion}</arg1>
                <arg2>22</arg2>
                <operator>lt</operator>
            </condition>
            <condition type="compareversions" id="jdkIsBeforeJava21Fix">
                <arg1>${jdkVersion}</arg1>
                <arg2>21.0.13.1</arg2>
                <operator>lt</operator>
            </condition>
            <condition type="and" id="unpatchedJava21">
                <condition type="ref" refid="jdkIsJava21OrNewer"/>
                <condition type="ref" refid="jdkIsBeforeJava22"/>
                <condition type="ref" refid="jdkIsBeforeJava21Fix"/>
            </condition>
            <xsl:text>&#10;    </xsl:text>
        </xsl:copy>
    </xsl:template>

    <!-- 5. no upper Java version limit, and panel text that does not expect one -->
    <xsl:template match="variables/variable[@name = 'JDKPathPanel.maxVersion']"/>

    <xsl:template match="resources">
        <xsl:copy>
            <xsl:apply-templates select="@* | node()"/>
            <res id="CustomLangPack.xml_eng" src="resources/nojre-langpack-eng.xml"/>
            <res id="HTMLInfoPanel.javaSecurity" src="about/java-security-warning.html"/>
            <xsl:text>&#10;    </xsl:text>
        </xsl:copy>
    </xsl:template>

</xsl:stylesheet>
