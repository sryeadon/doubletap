
local arm_gcc = vim.fn.exepath("arm-none-eabi-gcc")
local arm_gpp = vim.fn.exepath("arm-none-eabi-g++")

local cmd = {
    "clangd",
    "--background-index",
    "--clang-tidy",
    "--completion-style=detailed",
    "--header-insertion=iwyu",
}

local drivers = {}

if arm_gcc ~= "" then
    table.insert(drivers, arm_gcc)
end

if arm_gpp ~= "" then
    table.insert(drivers, arm_gpp)
end

if #drivers > 0 then
    table.insert(
        cmd,
        "--query-driver=" .. table.concat(drivers, ",")
    )
end

return {
    cmd = cmd,
}
