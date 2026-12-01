--!strict

local Report = require(script.Report)
local Simulator = require(script.Simulator)

local Balance = {}

function Balance.Run(): Simulator.Result
	return Simulator.Run()
end

function Balance.Report(): string
	return Report.Format(Simulator.Run())
end

function Balance.Print()
	print(Balance.Report())
end

return Balance
