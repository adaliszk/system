export-env {
    $env.config.hooks.pre_prompt = ($env.config.hooks.pre_prompt? | default [] | append {||
        if (which direnv | is-empty) { return }
        ^direnv export json | from json --strict | default {} | load-env
        if ($env.PATH | describe) == "string" {
            $env.PATH = ($env.PATH | split row (char env_sep))
        }
    })
}
