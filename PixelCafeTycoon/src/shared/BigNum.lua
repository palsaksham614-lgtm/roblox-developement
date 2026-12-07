-- BigNum: money as mantissa x 10^exponent, so balances can pass
-- quadrillion/quintillion without losing precision.
-- A BigNum is a plain table: { m = 2.46, e = 16 } means 2.46e16.

local BigNum = {}

local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc", "UD", "DD", "TD", "QaD", "QiD" }

local function normalize(m, e)
	if m == 0 then
		return { m = 0, e = 0 }
	end
	local shift = math.floor(math.log10(math.abs(m)))
	m = m / (10 ^ shift)
	e = e + shift
	while math.abs(m) >= 10 do
		m = m / 10
		e = e + 1
	end
	while math.abs(m) < 1 and m ~= 0 do
		m = m * 10
		e = e - 1
	end
	return { m = m, e = e }
end

function BigNum.new(m, e)
	return normalize(m or 0, e or 0)
end

function BigNum.fromNumber(n)
	if n == 0 then
		return { m = 0, e = 0 }
	end
	local e = math.floor(math.log10(math.abs(n)))
	return normalize(n / (10 ^ e), e)
end

function BigNum.clone(a)
	return { m = a.m, e = a.e }
end

function BigNum.compare(a, b)
	if a.m == 0 and b.m == 0 then return 0 end
	if a.e ~= b.e then return a.e > b.e and 1 or -1 end
	if a.m == b.m then return 0 end
	return a.m > b.m and 1 or -1
end

function BigNum.gte(a, b)
	return BigNum.compare(a, b) >= 0
end

function BigNum.add(a, b)
	if a.m == 0 then return BigNum.clone(b) end
	if b.m == 0 then return BigNum.clone(a) end
	local diff = a.e - b.e
	if diff > 15 then return BigNum.clone(a) end
	if diff < -15 then return BigNum.clone(b) end
	if diff >= 0 then
		return normalize(a.m + b.m / (10 ^ diff), a.e)
	else
		return normalize(b.m + a.m / (10 ^ (-diff)), b.e)
	end
end

function BigNum.sub(a, b)
	local neg = { m = -b.m, e = b.e }
	return BigNum.add(a, neg)
end

function BigNum.mul(a, b)
	return normalize(a.m * b.m, a.e + b.e)
end

function BigNum.mulNumber(a, n)
	if n == 0 or a.m == 0 then return { m = 0, e = 0 } end
	return BigNum.mul(a, BigNum.fromNumber(n))
end

-- multiply by (growth ^ count) safely for large counts
function BigNum.grow(base, growth, count)
	local result = BigNum.clone(base)
	for _ = 1, count do
		result = BigNum.mulNumber(result, growth)
	end
	return result
end

function BigNum.toNumberApprox(a)
	if a.e > 300 then return math.huge end
	return a.m * (10 ^ a.e)
end

function BigNum.format(a)
	if a.m == 0 then return "0" end
	if a.e < 3 then
		return tostring(math.floor(BigNum.toNumberApprox(a)))
	end
	local idx = math.floor(a.e / 3)
	local suffix = SUFFIXES[idx + 1] or ("e" .. a.e)
	local coeff = a.m * (10 ^ (a.e - idx * 3))
	local text = string.format("%.2f", coeff)
	text = text:gsub("(%..-)0+$", "%1"):gsub("%.$", "")
	return text .. suffix
end

function BigNum.serialize(a)
	return { m = a.m, e = a.e }
end

function BigNum.deserialize(t)
	if type(t) ~= "table" then return { m = 0, e = 0 } end
	return normalize(t.m or 0, t.e or 0)
end

return BigNum
