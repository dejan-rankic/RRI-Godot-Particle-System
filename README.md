# Laboratorij delcev

**Dejan Rankić · RRI 2026/27 · Godot – Geometrija in sredstva – Sistem delcev**

Kako iz istega oddajnika nastaneta počasen oblak dima in kratka eksplozija? V tej interaktivni sceni lahko med petimi učinki preklapljamo pri istem pogledu kamere. Tako lažje opazimo, kaj spremenijo smer, hitrost, pospešek in življenjska doba delcev.

![Ogenj nad merilno ploščadjo](docs/1.png)

## Zagon in upravljanje

1. Prenesi in razširi ZIP repozitorija ali ga kloniraj.
2. V upravljalniku projektov Godot 4.5.1 izberi **Import** in odpri datoteko `project.godot`.
3. Projekt odpri z izrisovalnikom Forward+ in pritisni **F5**. Scena se zgradi ob zagonu. Dodatki in zunanja grafična sredstva niso potrebni.

Učinek izberi s klikom na gumb ali s številko v zgornji vrstici tipkovnice. **Preslednica** ponovi izbrani učinek. Tipki **+** in **−** spremenita količino za 25 % osnovne vrednosti in znova zaženeta oddajnik. Nastavitev med 25 % in 200 % se ohrani ob menjavi učinka.

| Tipka | Učinek | Osnovno število | Življenjska doba | Pospešek po Y | Kaj opazujemo |
|---|---|---:|---:|---:|---|
| 1 | Ogenj | 600 | 1,35 s | +1,3 m/s² | Svetli delci se dvigajo, manjšajo in bledijo. |
| 2 | Dim | 160 | 3,2 s | +0,25 m/s² | Prosojni delci se širijo v oblak. |
| 3 | Dež | 1400 | 0,8 s | −5 m/s² | Podolgovate kaplje hitro dosežejo tla. |
| 4 | Sneg | 850 | 4,5 s | −0,15 m/s² | Snežinke padajo počasi in zanaša jih vstran. |
| 5 | Eksplozija | 500 | 1,6 s | −5 m/s² | Vsi delci izletijo hkrati. Po koncu pritisni preslednico. |

| Dim | Dež |
|---|---|
| ![Dim](docs/2.png) | ![Dež](docs/3.png) |
| **Sneg** | **Eksplozija** |
| ![Sneg](docs/4.png) | ![Eksplozija](docs/5.png) |

## Zakaj sistem delcev?

Za dež bi bilo zamudno ustvarjati in premikati vsako kapljo posebej. Z vozliščem `GPUParticles3D` gibanje množice delcev izračuna grafična kartica. V skripti določimo razpone hitrosti in velikosti, zato se posamezne poti razlikujejo. Godot sem izbral, ker lahko v isti sceni primerjam neprekinjeno oddajanje in enkraten izbruh ter za oba uporabim isti način izrisa.

## Postopek izdelave

1. V [glavno sceno](main.tscn) sem postavil ortografsko kamero in oddajnik. Funkcija `stage()` v [skripti](main.gd) zgradi krožno ploščad z oznakami in nevidno trkovno telo.
2. Funkcija `show_effect()` za izbrani učinek pripravi nov `ParticleProcessMaterial`. Za padavine dvigne izvor na 5,25 m in razširi območje oddajanja. Ob stiku s telesom `GPUParticlesCollisionBox3D` se kaplje in snežinke skrijejo.
3. Funkcija `sprite()` ustvari ploskev `QuadMesh` z mehkim radialnim prelivom, obrnjeno proti kameri. Barvni preliv spreminja prosojnost skozi čas, krivulja velikosti pa pri dimu narašča in pri ognju pada. Pri ognju in eksploziji se svetlost prekrivajočih se delcev sešteva.
4. Za eksplozijo sta vključena `one_shot` in `explosiveness = 1.0`. Pri ostalih učinkih `preprocess` vnaprej simulira eno življenjsko dobo, zato je učinek viden takoj.
5. Funkcija `refresh()` nastavi `amount`, posodobi podatke na zaslonu in znova zažene simulacijo. Prikazano število pomeni nastavljeno kapaciteto. Trenutno vidnih delcev je lahko manj zaradi trkov ali izteka življenjske dobe.

## Preizkus in kritična ocena

Preizkušeno v Godotu 4.5.1 na macOS z Apple M2 in Metal (Forward+). Pri prvem preizkusu so padavine ob robu ploščadi nadaljevale pot pod njo. Po dodajanju trkovnega telesa izginejo na višini tal. Telo je širše od ploščadi, zato kaplje tudi zunaj kroga izginejo na isti višini.

Za primerjavo izberi dim in štirikrat pritisni **+**. Pri 320 delcih je oblak gostejši, posamezne plasti pa se težje ločijo. Pri eksploziji je razlika med redkim in gostim izbruhom najbolje vidna takoj po pritisku preslednice. Prekrivanje prosojnih ploskev zahteva več izrisa. Hitrosti izrisa nisem meril, zato iz preizkusa ne sklepam o zmogljivosti drugih naprav.

Model je primeren za vizualne učinke. Dim se ne odziva na ovire, kaplje ne ustvarijo pljuska in sneg se ne kopiči. Za pljuske bi lahko ob trku sprožili drugi oddajnik.

## Primeri uporabe

- Ogenj označuje mesto za počitek v pustolovski igri.
- Dim iz motorja opozarja na poškodbo vozila.
- Naliv zmanjša vidljivost na dirkališču.
- Snežinke na smučišču pokažejo smer vetra.
- Iskre ob zadetku pokažejo mesto trka s kovino.
- Prah ob pristanku lika poudari silo udarca.
- Svetleča sled igralca vodi do skritega predmeta.
- Izbruh konfetov označi zaključek ravni.

## Viri

- [Godot – 3D particle systems](https://docs.godotengine.org/en/stable/tutorials/3d/particles/index.html)
- [GPUParticles3D](https://docs.godotengine.org/en/4.5/classes/class_gpuparticles3d.html)
- [ParticleProcessMaterial](https://docs.godotengine.org/en/4.5/classes/class_particleprocessmaterial.html)
