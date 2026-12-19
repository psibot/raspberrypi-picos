#!/usr/bin/env python3
"""
AtomDuckpad (atomduckpad.py) - convert classic DuckyScript into AtomDucky's token format.

AtomDucky types plain text literally and uses <TOKEN> (no spaces inside) for keys:
  <timeN>  delay N seconds        <RET>  enter        <SPC>  space
  <TAB> <ESC> <BSC>(backspace) <HOE>(home) <PGU> <PGD> <INS> <SCR>(prtscr)
  arrows <ARU> <ARD> <ARL> <ARR>
  held modifiers wrapped around a key for combos:
    <CTRL> <LALT> <LSHT> <GCMD>(gui/win/cmd)   e.g.  <GCMD>r<GCMD>  = Win/Cmd + R

Usage:
  ./scripts/atomduckpad.py payload.txt                 # print AtomDucky payload
  cat payload.txt | ./scripts/atomduckpad.py           # read stdin
  ./scripts/atomduckpad.py payload.txt -o atom.txt     # write to a file

Output is a single line (AtomDucky joins payload lines with no separator).
Keys with no AtomDucky mapping (END, DELETE, F1-F12, and combos needing them)
are skipped with a warning on stderr.
"""
import sys

SINGLE = {
    'ENTER': '<RET>', 'RETURN': '<RET>',
    'TAB': '<TAB>', 'ESCAPE': '<ESC>', 'ESC': '<ESC>',
    'SPACE': '<SPC>',
    'BACKSPACE': '<BSC>', 'BKSP': '<BSC>',
    'UP': '<ARU>', 'UPARROW': '<ARU>', 'DOWN': '<ARD>', 'DOWNARROW': '<ARD>',
    'LEFT': '<ARL>', 'LEFTARROW': '<ARL>', 'RIGHT': '<ARR>', 'RIGHTARROW': '<ARR>',
    'HOME': '<HOE>', 'PAGEUP': '<PGU>', 'PAGEDOWN': '<PGD>',
    'INSERT': '<INS>', 'PRINTSCREEN': '<SCR>', 'SCROLLLOCK': '<SLK>',
    'PAUSE': '<PAS>', 'BREAK': '<PAS>', 'NUMLOCK': '<NLK>',
    'APP': '<APP>', 'MENU': '<APP>', 'POWER': '<PWR>', 'CAPSLOCK': '<CAPS>',
    'GUI': '<GUI>', 'WINDOWS': '<GUI>', 'COMMAND': '<GUI>', 'WIN': '<GUI>',
}
MOD = {
    'CTRL': '<CTRL>', 'CONTROL': '<CTRL>',
    'ALT': '<LALT>', 'OPTION': '<LALT>',
    'SHIFT': '<LSHT>',
    'GUI': '<GCMD>', 'WINDOWS': '<GCMD>', 'COMMAND': '<GCMD>', 'WIN': '<GCMD>',
}
UNSUPPORTED = {'END', 'DELETE', 'DEL'} | {'F%d' % n for n in range(1, 13)}

warnings = []

def fmt_delay(ms):
    try:
        return '<time%s>' % ('%g' % (float(ms) / 1000.0))
    except ValueError:
        warnings.append("bad delay value '%s'" % ms)
        return ''

def combo(parts, lineno):
    mods, key = [], None
    for i, p in enumerate(parts):
        if p.upper() in MOD and i < len(parts) - 1:
            mods.append(MOD[p.upper()])
        else:
            key = p
    if key is None:
        return ''
    up = key.upper()
    if up in UNSUPPORTED:
        warnings.append("line %d: key '%s' has no AtomDucky mapping - skipped" % (lineno, key))
        return ''
    if up in SINGLE:
        keytok = SINGLE[up]
    elif len(key) == 1:
        keytok = key.lower() if key.isalpha() else key
    else:
        warnings.append("line %d: unknown key '%s' - skipped" % (lineno, key))
        return ''
    return ''.join(mods) + keytok + ''.join(reversed(mods))

def convert(text):
    out, last, default_delay = [], '', 0
    for lineno, raw in enumerate(text.splitlines(), 1):
        line = raw.strip()
        if not line:
            continue
        sp = line.split(None, 1)
        cmd, arg = sp[0].upper(), (sp[1] if len(sp) > 1 else '')

        if cmd == 'REM':
            continue
        if cmd in ('DEFAULT_DELAY', 'DEFAULTDELAY'):
            try:
                default_delay = int(arg)
            except ValueError:
                default_delay = 0
            continue
        if cmd == 'REPEAT':
            try:
                n = int(arg)
            except ValueError:
                n = 1
            out.append(last * n)
            continue

        if cmd == 'DELAY':
            chunk = fmt_delay(arg)
        elif cmd in ('STRING', 'STRINGLN'):
            if '<' in arg or '>' in arg:
                warnings.append("line %d: STRING has < or > which AtomDucky may read as a token" % lineno)
            chunk = arg + ('<RET>' if cmd == 'STRINGLN' else '')
        elif cmd in ('ENTER', 'RETURN'):
            chunk = '<RET>'
        elif cmd in SINGLE and not arg:
            chunk = SINGLE[cmd]
        elif cmd in MOD or (cmd in SINGLE and arg):
            chunk = combo(line.replace('-', ' ').split(), lineno)
        else:
            warnings.append("line %d: unknown command '%s' - skipped" % (lineno, cmd))
            continue

        if default_delay and cmd != 'DELAY':
            chunk = fmt_delay(default_delay) + chunk
        if chunk:
            out.append(chunk)
            last = chunk
    return ''.join(out)

def main():
    args = sys.argv[1:]
    outfile = None
    if '-o' in args:
        i = args.index('-o')
        outfile = args[i + 1]
        del args[i:i + 2]
    text = open(args[0]).read() if args else sys.stdin.read()
    result = convert(text)
    for w in warnings:
        sys.stderr.write('[!] ' + w + '\n')
    if outfile:
        open(outfile, 'w').write(result + '\n')
        sys.stderr.write('[*] wrote %s\n' % outfile)
    else:
        sys.stdout.write(result + '\n')

if __name__ == '__main__':
    main()
