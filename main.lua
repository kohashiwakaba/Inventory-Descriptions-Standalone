
--- STANDALONE OR IMPORTED MODS MUST INCLUDE THIS LINE FOR MOD CONFLIT PREVENTATION
if (_wakaba and not wakaba.Flags.useStandaloneInvdesc) then return end
--- AND REMOVE NEXT LINE
-- if (wakaba.Flags.useStandaloneInvdesc) then return end

if not (REPENTANCE or REPENTANCE_PLUS) then return end
if not EID then return end
if EIDKR then return end

if REPENTANCE_PLUS and REPENTOGON then
	include("richer-chan.core") -- version 3.x, REPENTOGON only
else
	include("legacy.core") -- version 2.x, no longer maintained
end