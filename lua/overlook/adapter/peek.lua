local api = vim.api
local M = {}

--- Gets the options required for the peek popup for the definition under the cursor.
--- Returns nil if no definition is found or an error occurs.
---@param file QuickfixListFile
---@return table | nil opts Table suitable for overlook.ui.create_popup, or nil on error/not found.
function M.get(file)
  -- If we have a target_location, proceed...
  local target_uri = file.user_data.targetUri
  local target_range = file.user_data.targetRange

  -- Convert URI to buffer number and filename
  local target_bufnr = vim.uri_to_bufnr(target_uri)
  local target_filepath = vim.uri_to_fname(target_uri) -- Use fname for title

  if not api.nvim_buf_is_valid(target_bufnr) then
    -- Attempt to load the buffer if it's just not loaded yet
    vim.cmd("edit " .. vim.fn.fnameescape(target_filepath))
    target_bufnr = vim.uri_to_bufnr(target_uri) -- Re-evaluate bufnr
    if not api.nvim_buf_is_valid(target_bufnr) then
      vim.notify(
        "Overlook Error: Could not load or find valid buffer for definition: " .. target_filepath,
        vim.log.levels.ERROR
      )
      return nil
    end
  end

  -- LSP ranges are 0-indexed, Neovim API/UI uses 1-based
  local target_lnum = target_range.start.line + 1
  local target_col = target_range.start.character + 1 -- Use start character for column positioning

  local display_path = vim.fn.fnamemodify(target_filepath, ":~:.") -- Title content

  -- Return the options table for the popup
  local opts = {
    target_bufnr = target_bufnr,
    lnum = target_lnum,
    col = target_col,
    title = display_path,
  }
  return opts
end

return M
