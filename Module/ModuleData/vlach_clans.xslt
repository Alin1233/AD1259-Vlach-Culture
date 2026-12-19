<!--
	AD1259 - Vlach Culture : clan patch (applied to the merged Factions data, see
	vlach_settlements.xslt for how .xslt patches work).

	Effect: AD1259's single clan "Vlachs of Muntenia and Oltenia" (clan_bulgaria_3) becomes
	the clan of Seneslau, voivode east of the Olt in the 1247 Diploma: Vlach culture, the
	name "Seneslau" and Giurgiu (in Muntenia) as its home instead of Bacau. It keeps its
	towns (Bacau, Giurgiu) and stays a vassal clan of the Kingdom of Bulgaria (super_faction
	unchanged). The other Vlach lords move to the clans in vlach_generated_clans.xml
	(see vlach_heroes.xslt).
	A clan's culture decides the troops its lords start with and recruit.
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
	<xsl:output omit-xml-declaration="yes"/>

	<xsl:template match="@*|node()">
		<xsl:copy>
			<xsl:apply-templates select="@*|node()"/>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="Faction[@id='clan_bulgaria_3']/@culture">
		<xsl:attribute name="culture">Culture.vlach</xsl:attribute>
	</xsl:template>

	<xsl:template match="Faction[@id='clan_bulgaria_3']/@name">
		<xsl:attribute name="name">{=ad1259vlach_clan_bulgaria_3}Seneslau</xsl:attribute>
	</xsl:template>

	<xsl:template match="Faction[@id='clan_bulgaria_3']/@initial_home_settlement">
		<xsl:attribute name="initial_home_settlement">Settlement.town_giurgiu</xsl:attribute>
	</xsl:template>
</xsl:stylesheet>
