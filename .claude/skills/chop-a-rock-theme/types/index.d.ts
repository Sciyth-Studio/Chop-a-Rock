export type Chopping = boolean

declare module 'claude-code' {
  interface PluginState {
    'chop-a-rock-theme': { chopping: Chopping }
  }
}
