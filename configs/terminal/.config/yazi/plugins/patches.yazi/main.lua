--- @since 26.5.6
--- @sync entry

-- Runs after split-tabs's spl_activate so these patches win over its own
local function entry()
	-- row caps otherwise use style_rev(), hardcoding bg = App.bg() on hover only
	Entity.padding = function(self) return " " end
	Linemode.padding = function(self) return " " end

	Header.cwd = function(self)
		local w = self._area.w
		if #cx.tabs < 2 then
			local s = ya.readable_path(tostring(self._current.cwd))
			return ui.Span(ui.truncate(s, { max = w, rtl = true })):style(th.mgr.cwd)
		end

		local mid = math.floor(w / 2) - 1
		local active = cx.tabs.idx == 2 and 2 or 1

		local p1 = ui.truncate(ya.readable_path(tostring(cx.tabs[1].current.cwd)), { max = mid, rtl = true })
		local p1_pad = mid - #p1
		if p1_pad > 0 then
			p1 = p1 .. string.rep(" ", p1_pad)
		end

		local right_avail = w - mid - 1
		local p2 = ui.truncate(ya.readable_path(tostring(cx.tabs[2].current.cwd)), { max = right_avail, rtl = true })
		local pad = right_avail - #p2
		if pad > 0 then
			p2 = string.rep(" ", pad) .. p2
		end

		local s_active = th.tabs.active:patch(ui.Style():bg("reset"))
		local s_inactive = th.tabs.inactive:patch(ui.Style():bg("reset"))

		return ui.Line {
			ui.Span(p1):style(active == 1 and s_active or s_inactive),
			ui.Span(" "),
			ui.Span(p2):style(active == 2 and s_active or s_inactive),
		}
	end

	ui.render()
end

return { entry = entry }
