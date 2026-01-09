Config = {}

Config.Debug = false
Config.EnableCompatibility = true

Config.Notify = {
    duration = 5000,
    types = {
        ['success'] = {
            title = 'SUCCESS',
            icon = 'fa-solid fa-circle-check',
            sound = 'success.ogg'
        },
        ['error'] = {
            title = 'ERROR',
            icon = 'fa-solid fa-circle-xmark',
            sound = 'error.ogg'
        },
        ['info'] = {
            title = 'INFORMATION',
            icon = 'fa-solid fa-circle-info',
            sound = nil
        },
        ['warning'] = {
            title = 'WARNING',
            icon = 'fa-solid fa-triangle-exclamation',
            sound = 'error.ogg'
        },
        ['police'] = {
            title = 'POLICE DEPT',
            icon = 'fa-solid fa-shield-halved',
            sound = 'radio.ogg'
        }
    }
}