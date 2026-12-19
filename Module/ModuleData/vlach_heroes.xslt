<!--
	AD1259 - Vlach Culture : hero patch (applied to the merged Heroes data, see
	vlach_settlements.xslt for how .xslt patches work).

	Effect: the Vlach nobles are split into the four polities of the 1247 Diploma of the
	Knights Hospitaller (clans defined in vlach_generated_clans.xml):
	  Seneslau (clan_bulgaria_3)  Seneslau, Ioana                      (unchanged)
	  Litovoi                     Litovoi, Eufrosina, Bărbat, Floarea
	  Ioan                        Ioan, his wife Velica and son Stan
	  Farcaş                      Farcaş, his wife Neaga and daughter Rada
	Velica, Stan, Neaga and Rada are new (vlach_generated_nobles.xml and _heroes.xml); here
	the two kenezes only get their wives as spouses. Spouses stay in the same clan. All four
	clans are vassals of Bulgaria.
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
	<xsl:output omit-xml-declaration="yes"/>

	<xsl:template match="@*|node()">
		<xsl:copy>
			<xsl:apply-templates select="@*|node()"/>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="Hero[@id='lord_bulgaria_3e' or @id='lord_bulgaria_3f' or @id='lord_bulgaria_3g' or @id='lord_bulgaria_3h']/@faction">
		<xsl:attribute name="faction">Faction.vlach_clan_litovoi</xsl:attribute>
	</xsl:template>

	<xsl:template match="Hero[@id='lord_bulgaria_3c']/@faction">
		<xsl:attribute name="faction">Faction.vlach_clan_ioan</xsl:attribute>
		<xsl:attribute name="spouse">Hero.vlach_lord_ioan_wife</xsl:attribute>
	</xsl:template>

	<xsl:template match="Hero[@id='lord_bulgaria_3d']/@faction">
		<xsl:attribute name="faction">Faction.vlach_clan_farcas</xsl:attribute>
		<xsl:attribute name="spouse">Hero.vlach_lord_farcas_wife</xsl:attribute>
	</xsl:template>
</xsl:stylesheet>
