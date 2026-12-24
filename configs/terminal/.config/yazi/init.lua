require("full-border"):setup { set = "rounded" }
require("git"):setup { order = 1500 }

-- split-tabs patches Header.cwd() to show both panes' paths side by side
Header._left = { { "cwd", id = 1, order = 1000 } }
Header._right = {}

-- Active pane gets a gray wash; computed before chaining into full-border's
-- Tab.build, which shrinks each chunk by a row and would shrink the fill too
local tab_build = Tab.build
Tab.build = function(self, ...)
	local c = self._chunks
	if c[3] and c[3].w == 0 then
		-- the divider is the right pane's first column, so only that side needs trimming
		local active = cx.tabs.idx == 2 and c[2]:pad(ui.Pad.left(1)) or c[1]
		-- one row taller, so the tint also covers this pane's path in the header
		active = ui.Rect { x = active.x, y = active.y - 1, w = active.w, h = active.h + 1 }
		self._base = ya.list_merge(self._base or {}, {
			ui.Fill(active):style(ui.Style():bg("#22271e")),
		})
	end

	tab_build(self, ...)
end

-- split-tabs draws its preview-panel border unstyled; done at redraw because
-- its Tab.build wraps ours and only adds that child after ours has returned
local tab_redraw = Tab.redraw
Tab.redraw = function(self)
	for _, child in ipairs(self._children or {}) do
		if child._id == "border" then
			child._elements = {
				ui.Border(ui.Edge.ALL):area(child._area):type(ui.Border.ROUNDED):style(th.mgr.border_style),
			}
			break
		end
	end
	return tab_redraw(self)
end

ya.emit("plugin", { "split-tabs", "spl_activate" })
ya.emit("plugin", { "patches" }) -- runs after, so it wins over spl_activate's own patches

Root.layout = function(self)
	self._chunks = ui.Layout()
		:direction(ui.Layout.VERTICAL)
		:constraints({
			ui.Constraint.Length(1), -- header
			ui.Constraint.Fill(1), -- content
			ui.Constraint.Length(1), -- status
		})
		:split(self._area)
end

Root.build = function(self)
	self._children = {
		Backdrop:new(self._area),
		Header:new(self._chunks[1]:pad(ui.Pad.x(1)), cx.active),
		Tab:new(self._chunks[2], cx.active),
		Status:new(self._chunks[3]:pad(ui.Pad.x(1)), cx.active),
		Modal:new(self._area),
	}
end

-- Footer: state that is active (selection, yank, filter, sort), else folder totals
function Status:info()
	local tab, files, parts = self._tab, self._current.files, {}
	local function add(fmt, ...) parts[#parts + 1] = string.format(fmt, ...) end

	if #tab.selected > 0 then
		add("%d selected", #tab.selected)
	end
	if #cx.yanked > 0 then
		add("%d %s", #cx.yanked, cx.yanked.is_cut and "cut" or "yanked")
	end

	local cwd = self._current.cwd
	if cwd.spec.is_search then
		add("search: %s", cwd.spec.domain)
	end
	if files.filter then
		add("filter: %s", files.filter)
	end
	if tab.finder then
		add("find: %s", tab.finder)
	end
	-- defaults mirror yazi.toml
	if tab.pref.sort_by ~= "alphabetical" or tab.pref.sort_reverse then
		add("sort: %s%s", tab.pref.sort_by, tab.pref.sort_reverse and " (rev)" or "")
	end
	if tab.pref.show_hidden then
		add("hidden shown")
	end

	local h = self._current.hovered
	if h and (tab.mode.is_select or tab.mode.is_unset) then
		add("%s  %s", ya.readable_size(h.cha.len), os.date("%Y-%m-%d %H:%M", math.floor(h.cha.mtime or 0)))
	end

	if #parts == 0 then
		add("%d items", #files)
	end
	return ui.Span(" " .. table.concat(parts, "  ·  ") .. " "):style(ui.Style():fg("reset"):bg("reset"))
end

Status._left = { { "info", id = 1, order = 1000 } }
Status._right = {
	{ "perm", id = 2, order = 1000 },
	{ "position", id = 3, order = 2000 },
}
