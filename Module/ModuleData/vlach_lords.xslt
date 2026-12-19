<!--
	AD1259 - Vlach Culture : noble patch (applied to the merged NPCCharacters data, see
	vlach_settlements.xslt for how .xslt patches work).

	Effect: the eight Vlach nobles (clans Seneslau, Litovoi, Ioan and Farcaş)
	- get the Vlach culture (their children are then born Vlach and get Romanian names);
	- wear Vlach noble gear (rosters vlach_lord_combat, vlach_lord_noncombat and
	  vlach_noble_lady, designed in tools/vlach.config.psd1) instead of AD1259's Western
	  crusader outfits (great helms, surcoats, heater shields);
	- three names get their Romanian or historical form.
	Faces, traits and family ties are unchanged.
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
	<xsl:output omit-xml-declaration="yes"/>

	<xsl:template match="@*|node()">
		<xsl:copy>
			<xsl:apply-templates select="@*|node()"/>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="NPCCharacter[
		  @id='lord_bulgaria_3a' or @id='lord_bulgaria_3b' or @id='lord_bulgaria_3c' or @id='lord_bulgaria_3d'
		or @id='lord_bulgaria_3e' or @id='lord_bulgaria_3f' or @id='lord_bulgaria_3g' or @id='lord_bulgaria_3h'
		]/@culture">
		<xsl:attribute name="culture">Culture.vlach</xsl:attribute>
	</xsl:template>

	<!-- Gear: noblemen -->
	<xsl:template match="NPCCharacter[
		  @id='lord_bulgaria_3a' or @id='lord_bulgaria_3c' or @id='lord_bulgaria_3d'
		or @id='lord_bulgaria_3e' or @id='lord_bulgaria_3g'
		]/Equipments">
		<Equipments>
			<EquipmentSet id="vlach_lord_combat"/>
			<EquipmentSet id="vlach_lord_noncombat" equipmentType="Civilian"/>
		</Equipments>
	</xsl:template>

	<!-- Gear: noblewomen (battle gear as the men, as AD1259 does) -->
	<xsl:template match="NPCCharacter[@id='lord_bulgaria_3b' or @id='lord_bulgaria_3f' or @id='lord_bulgaria_3h']/Equipments">
		<Equipments>
			<EquipmentSet id="vlach_lord_combat"/>
			<EquipmentSet id="vlach_noble_lady" equipmentType="Civilian"/>
		</Equipments>
	</xsl:template>

	<!-- "Johannes" is the Latin spelling used in the 1247 Diploma of the Knights Hospitaller. -->
	<xsl:template match="NPCCharacter[@id='lord_bulgaria_3c']/@name">
		<xsl:attribute name="name">{=ad1259vlach_lord_bulgaria_3c}Ioan, Kenez of South Oltenia</xsl:attribute>
	</xsl:template>

	<xsl:template match="NPCCharacter[@id='lord_bulgaria_3f']/@name">
		<xsl:attribute name="name">{=ad1259vlach_lord_bulgaria_3f}Eufrosina</xsl:attribute>
	</xsl:template>

	<!-- AD1259 made Bărbat a second "Voivod of North Oltenia"; he was Litovoi's brother. -->
	<xsl:template match="NPCCharacter[@id='lord_bulgaria_3g']/@name">
		<xsl:attribute name="name">{=ad1259vlach_lord_bulgaria_3g}Bărbat, Brother of Litovoi</xsl:attribute>
	</xsl:template>
</xsl:stylesheet>
