class_name SkillTreeSlot
extends Resource
## Jedno miejsce w kwiecie umiejętności (SkillTree): umiejętność, pierścień (etap bloomu, w którym się
## otwiera) i strona płatka. Płatek bierze się z umiejętności (Skill.petal).

@export var skill: Skill
@export_range(0, 3) var stage := 0  ## 0 nasiono, 1 kiełek, 2 pąk, 3 rozkwit
@export_range(0, 1) var side := 0  ## 0 lewa, 1 prawa strona płatka
