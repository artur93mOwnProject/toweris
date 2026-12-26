"""Utwory gry [?]: nuty i aranżacja. Melodia to takty rozdzielone `|`, w takcie pary: nuta i długość w ósemkach
(r = pauza). Wspólny motyw bohatera (G C D E) wraca w tytule, na mapie świata i w zakończeniu."""

HERO_THEME = ("C G Am F C G F G Am Em F C Dm G C G", """G4 2 C5 3 D5 1 E5 2 | D5 4 B4 2 G4 2 | C5 3 D5 1 E5 2 G5 2 | A5 3 G5 1 F5 2 E5 2 |
    E5 4 G4 2 C5 2 | D5 3 E5 1 D5 2 B4 2 | C5 2 A4 2 F4 2 A4 2 | B4 4 D5 4 |
    E5 3 D5 1 C5 2 A4 2 | G5 4 E5 2 B4 2 | A5 3 G5 1 F5 2 C5 2 | G5 4 E5 4 |
    F5 3 E5 1 D5 2 A4 2 | G5 3 F5 1 D5 2 B4 2 | C5 6 G4 2 | D5 2 B4 2 G4 4""")
VILLAGE_A = ("C F C G Am F Dm G C F C G F G C C", """E5 2 G5 2 E5 2 | A4 2 C5 2 F5 2 | E5 3 D5 1 C5 2 | D5 4 G4 2 |
    C5 2 E5 2 A5 2 | G5 1 F5 1 C5 2 A4 2 | D5 2 F5 2 A5 2 | G5 4 r 2 |
    E5 2 G5 2 C6 2 | A5 3 G5 1 F5 2 | G5 2 E5 2 C5 2 | D5 3 E5 1 D5 2 |
    C5 2 F5 2 A5 2 | G5 2 D5 2 B4 2 | C5 6 | r 2 G4 2 C5 2""")
VILLAGE_B = ("Am Em F C Dm Am F G Am Em F C F G C G", """A5 3 G5 1 E5 2 | G5 4 B4 2 | A4 2 C5 2 F5 2 | E5 4 C5 2 |
    F5 3 E5 1 D5 2 | E5 2 C5 2 A4 2 | C5 2 F5 2 A5 2 | G5 6 |
    A5 2 C6 2 A5 2 | B5 2 G5 2 E5 2 | F5 2 A5 2 F5 2 | G5 4 E5 2 |
    A5 2 G5 2 F5 2 | G5 2 F5 2 D5 2 | C5 4 E5 2 | D5 2 B4 2 G4 2""")
KOHAKU = ("Am G F G Am G Em Am C G Am Em F G Am Am", """A4 2 C5 1 D5 1 E5 2 E5 2 | D5 2 B4 1 D5 1 G5 2 D5 2 | C5 2 A4 1 C5 1 F5 2 E5 2 | D5 4 B4 2 G4 2 |
    A4 2 C5 1 D5 1 E5 2 A5 2 | G5 2 E5 1 D5 1 B4 2 D5 2 | E5 2 D5 1 B4 1 G4 2 B4 2 | A4 6 r 2 |
    G5 3 E5 1 C5 2 E5 2 | D5 3 E5 1 D5 2 B4 2 | C5 2 E5 2 A5 2 G5 2 | E5 4 B4 4 |
    A5 2 F5 1 A5 1 G5 2 F5 2 | G5 2 D5 1 G5 1 F5 2 D5 2 | E5 3 D5 1 C5 2 B4 2 | A4 6 r 2""")
WORLD = ("C Bb F C Am F G G F G Em Am Dm F G G", """G4 2 C5 3 D5 1 E5 2 | F5 3 D5 1 Bb4 2 D5 2 | C5 4 A4 2 C5 2 | G4 4 E5 4 |
    E5 3 D5 1 C5 2 E5 2 | A5 4 F5 2 C5 2 | D5 3 E5 1 D5 2 B4 2 | G5 6 G4 2 |
    A5 3 G5 1 F5 2 C5 2 | B5 3 A5 1 G5 2 D5 2 | G5 3 E5 1 B4 2 E5 2 | C6 4 A5 4 |
    F5 2 A5 2 D6 2 C6 2 | A5 4 F5 2 A5 2 | G5 3 A5 1 B5 2 G5 2 | D5 4 G4 4""")
FOREST = ("Dm G Dm C F C Dm Dm Dm G Dm C F C Dm Dm", """D5 4 F5 2 A5 2 | G5 6 r 2 | F5 3 E5 1 D5 2 A4 2 | C5 4 E5 4 |
    F5 4 C5 2 A4 2 | G4 3 C5 1 E5 2 C5 2 | D5 6 r 2 | r 8 |
    A5 4 F5 2 D5 2 | B5 4 G5 4 | A5 3 G5 1 F5 2 D5 2 | E5 4 C5 4 |
    A4 2 C5 2 F5 2 A5 2 | G5 4 E5 4 | D5 8 | r 8""")
HOLLOW = ("Em Em C Am Em D C B", """E5 3 B4 1 r 4 | G5 3 F#5 1 B4 4 | E5 4 C5 4 | A4 3 C5 1 E5 4 |
    r 2 B4 2 E5 2 G5 2 | F#5 4 D5 4 | E5 3 D5 1 C5 4 | B4 4 D#5 4""")
BATTLE = ("Am Am F G Am Am Dm E F G Em Am Dm E Am E", """A4 1 C5 1 E5 2 A5 2 G5 2 | E5 4 C5 2 E5 2 | F5 2 A5 2 C6 2 A5 2 | B5 3 A5 1 G5 2 D5 2 |
    A4 1 C5 1 E5 2 A5 2 B5 2 | C6 4 B5 2 A5 2 | F5 2 A5 2 D5 2 F5 2 | E5 4 G#5 4 |
    A5 3 G5 1 F5 2 C5 2 | B5 3 A5 1 G5 2 D5 2 | G5 2 E5 2 B4 2 E5 2 | A5 4 C5 2 E5 2 |
    F5 2 D5 2 A5 2 F5 2 | E5 2 G#5 2 B5 2 D6 2 | C6 3 B5 1 A5 4 | G#5 2 B5 2 E5 4""")
BOSS = ("Dm Dm Bb C Dm Eb Dm A Gm Dm Eb A Bb C A A", """D5 1 r 1 D5 1 F5 1 A5 2 G#5 2 | A5 4 F5 2 D5 2 | Bb5 3 A5 1 F5 2 D5 2 | C6 3 Bb5 1 G5 2 E5 2 |
    D5 1 r 1 D5 1 F5 1 A5 2 D6 2 | Eb6 4 Bb5 2 G5 2 | A5 2 F5 2 D5 2 F5 2 | E5 4 C#5 4 |
    G5 2 Bb5 2 D6 2 Bb5 2 | A5 3 G5 1 F5 2 D5 2 | G5 2 Eb5 2 Bb5 2 G5 2 | E5 2 G5 2 A5 2 C#6 2 |
    D6 3 C6 1 Bb5 2 F5 2 | E6 3 D6 1 C6 2 G5 2 | C#6 4 A5 2 E5 2 | A5 2 G5 2 E5 2 C#5 2""")

# utwór: tempo (ćwierćnuty na minutę), ósemki w takcie, transpozycja, pogłos i części:
# (akordy i melodia, instrument melodii, akompaniament, perkusja)
SONGS = {
    "title": dict(bpm=84, beats=8, key=2, room=0.5, parts=[
        (HERO_THEME, "flute", "harp", ""), (HERO_THEME, "strings+bell", "harp", "soft")]),
    "village": dict(bpm=116, beats=6, key=5, room=0.35, parts=[
        (VILLAGE_A, "flute", "waltz", ""), (VILLAGE_B, "reed", "waltz", "waltz"), (VILLAGE_A, "flute+bell", "waltz", "waltz")]),
    "home": dict(bpm=84, beats=6, key=0, room=0.45, parts=[(VILLAGE_A, "bell", "waltz", "")]),
    "kohaku": dict(bpm=104, beats=8, key=0, room=0.35, parts=[
        (KOHAKU, "pluck", "stroll", "light"), (KOHAKU, "reed", "stroll", "light")]),
    "world": dict(bpm=126, beats=8, key=0, room=0.35, parts=[
        (WORLD, "brass", "march", "march"), (WORLD, "flute+strings", "march", "march")]),
    "forest": dict(bpm=88, beats=8, key=0, room=0.6, parts=[(FOREST, "flute", "harp", "")]),
    "hollow": dict(bpm=72, beats=8, key=0, room=0.9, parts=[
        (HOLLOW, "bell", "drone", ""), (HOLLOW, "flute", "drone", "deep")]),
    "battle": dict(bpm=152, beats=8, key=0, room=0.2, parts=[
        (BATTLE, "reed", "drive", "rock"), (BATTLE, "brass", "drive", "rock")]),
    "boss": dict(bpm=160, beats=8, key=0, room=0.25, parts=[
        (BOSS, "brass", "drive", "rock"), (BOSS, "reed+strings", "drive", "heavy")]),
    "ending": dict(bpm=76, beats=8, key=0, room=0.55, parts=[
        (HERO_THEME, "bell", "harp", ""), (HERO_THEME, "flute+strings", "harp", "soft")]),
}
