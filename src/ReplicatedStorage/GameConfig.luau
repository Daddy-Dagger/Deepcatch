local GameConfig = {}

GameConfig.Pool = {
	MinX = -75,
	MaxX = 75,
	MinY = -135,
	MaxY = 0,
	MinZ = -85,
	MaxZ = 45,
	CenterZ = -10,
	DropStartY = 2,
}

GameConfig.Propeller = {
	DropSpeed = 24,
	SteerSpeed = 34,
	BiteRadius = 15,
	BiteDecayRate = 0.35,
}

GameConfig.Pull = {
	MaxTapRatePerSec = 9,
	TapProgressBase = 0.085,
	TensionDecayPerSec = 0.30,
	ThrashTensionPerTap = 0.28,
	ThrashGraceSec = 0.35,
	MaxTapLuckBonus = 0.15,
}

GameConfig.Aquarium = {
	MaxSlots = 10,
	ZoneBaseCashPerSec = 5,
	SellSecondsMultiplier = 30,
}

GameConfig.RarityMultipliers = {
	Common = 1,
	Rare = 3,
	Epic = 10,
	Legendary = 40,
	Mythic = 200,
}

GameConfig.SizeRolls = {
	{ Name = "Normal", Chance = 0.85, Mult = 1, Scale = 1.0 },
	{ Name = "Big",    Chance = 0.12, Mult = 2, Scale = 1.35 },
	{ Name = "Giant",  Chance = 0.03, Mult = 5, Scale = 1.75 },
}

GameConfig.MutationRolls = {
	{ Name = "None",    Chance = 0.92,  Mult = 1,   Color = nil },
	{ Name = "Golden",  Chance = 0.06,  Mult = 5,   Color = Color3.fromRGB(255, 215, 50) },
	{ Name = "Glowing", Chance = 0.018, Mult = 10,  Color = Color3.fromRGB(90, 245, 255) },
	{ Name = "Void",    Chance = 0.002, Mult = 50,  Color = Color3.fromRGB(165, 55, 255) },
}

GameConfig.FishTypes = {
	{
		Id = "clownfish",
		Name = "Clownfish",
		Rarity = "Common",
		Color = Color3.fromRGB(255, 135, 45),
		Size = Vector3.new(2.4, 1.4, 1.2),
		SwimSpeed = 6,
		DodgeSpeed = 8,
		BiteTime = 0.6,
		ThrashInterval = 99,
		ThrashDuration = 0,
		PullDifficulty = 1.0,
		DepthRange = {-5, -35},
	},
	{
		Id = "pufferfish",
		Name = "Pufferfish",
		Rarity = "Common",
		Color = Color3.fromRGB(245, 220, 95),
		Size = Vector3.new(2.6, 2.2, 2.2),
		SwimSpeed = 5,
		DodgeSpeed = 7,
		BiteTime = 0.7,
		ThrashInterval = 99,
		ThrashDuration = 0,
		PullDifficulty = 1.0,
		DepthRange = {-5, -45},
	},
	{
		Id = "reeftang",
		Name = "Reef Tang",
		Rarity = "Rare",
		Color = Color3.fromRGB(60, 165, 255),
		Size = Vector3.new(3.0, 1.8, 1.2),
		SwimSpeed = 10,
		DodgeSpeed = 15,
		BiteTime = 1.4,
		ThrashInterval = 3.2,
		ThrashDuration = 1.1,
		PullDifficulty = 0.8,
		DepthRange = {-25, -75},
	},
	{
		Id = "lionfish",
		Name = "Lionfish",
		Rarity = "Epic",
		Color = Color3.fromRGB(210, 65, 120),
		Size = Vector3.new(3.4, 2.2, 1.5),
		SwimSpeed = 13,
		DodgeSpeed = 20,
		BiteTime = 1.9,
		ThrashInterval = 2.5,
		ThrashDuration = 1.3,
		PullDifficulty = 0.65,
		DepthRange = {-45, -100},
	},
	{
		Id = "barracuda",
		Name = "Barracuda",
		Rarity = "Legendary",
		Color = Color3.fromRGB(165, 215, 235),
		Size = Vector3.new(5.2, 1.6, 1.4),
		SwimSpeed = 17,
		DodgeSpeed = 26,
		BiteTime = 2.4,
		ThrashInterval = 2.0,
		ThrashDuration = 1.4,
		PullDifficulty = 0.52,
		DepthRange = {-70, -125},
	},
}

return GameConfig
