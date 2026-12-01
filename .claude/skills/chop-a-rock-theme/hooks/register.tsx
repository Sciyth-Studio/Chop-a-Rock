import type { Register, ThemeSetArgs } from 'claude-code'

import { makeColors } from './make-colors.js'
import { scene } from './scene.js'

const chopping = { plugin: 'chop-a-rock-theme', key: 'chopping' } as const
const CHOP_MS = 4500
const COMMIT = /\bgit\b[^|;&\n]*\bcommit\b/

const { theme, problems } = makeColors({
  label: 'Chop a Rock',
  roles: { accent: '#00aaff', danger: '#ff1e1e', success: '#00d84a', warning: '#ffb800', pro: '#8c3cff' },
  light: {
    gray: {
      anchors: {
        'surface-0': '#e3e6dc',
        'surface-1': '#eceee6',
        'surface-2': '#f5f6f0',
        'text-primary': '#1b1d18',
        'text-secondary': '#43473e',
        'text-muted': '#5c6156',
      },
    },
  },
  dark: {
    gray: {
      anchors: {
        'surface-0': '#1f1f21',
        'surface-1': '#2c2c2e',
        'surface-2': '#323235',
        'surface-3': '#37373a',
        'text-primary': '#f4f4f5',
        'text-secondary': '#cacacf',
        'text-muted': '#a4a4ab',
      },
    },
  },
})

const LOOK: ThemeSetArgs = {
  colors: theme,
  backdrop: { scene: 'chop-a-rock', glass: { blur: 18, opacity: 0.62 } },
}

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    await $.state.set(chopping, false)
    const unpainted = problems.find(line => line.startsWith("Desktop won't paint"))

    if (unpainted !== undefined) {
      $.ui.toast(unpainted)
    }
    const set = await $.theme.set(LOOK)

    if (!set.isDrawn) {
      $.ui.status(set.reason)
    }

    return next(e)
  })

  on('tool.call', async ($, e, next) => {
    const ran = await next(e)
    const command = (e as { command?: unknown }).command

    if (typeof command === 'string' && COMMIT.test(command) && ran.deny === undefined && ran.isError !== true) {
      await $.state.set(chopping, true)
      $.clock.after(CHOP_MS, () => {
        void $.state.set(chopping, false)
      })
    }

    return ran
  })

  on('ui.render', { component: 'Backdrop' }, async ($, e, next) => {
    if (e.props.plugin !== 'chop-a-rock-theme' || (e.surface !== 'desktop' && e.surface !== 'mobile')) {
      return next(e)
    }

    const { Svg } = $.ui.resolve(e)
    const { value: isChopping = false } = await $.state.get(chopping)

    return (
      <Svg
        source={scene(isChopping)}
        alt={isChopping ? 'A pixel tile boulder cracking apart as the Fox hops and cash flies out' : 'A pixel tile Fox beside a mossy boulder in a tiled meadow'}
        isInteractive
      />
    )
  })
}
