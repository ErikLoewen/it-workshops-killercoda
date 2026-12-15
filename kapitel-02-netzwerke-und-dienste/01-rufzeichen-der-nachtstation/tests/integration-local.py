"""Optional root integration test. Only run in an explicitly disposable Linux VM/container.
Requires pexpect. Creates and removes a dedicated lab account and its home.
"""
import argparse
import json, os, pathlib, pwd, shutil, socket, subprocess, tempfile, time, pexpect
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--disposable', action='store_true', required=True, help='Confirm this is a disposable lab, not a production host.')
parser.add_argument('--allow-editor-shim', action='store_true', help='Local-only test substitute if nano is absent; does not test Nano or package installation.')
args=parser.parse_args()
base=pathlib.Path(__file__).resolve().parents[1]
state=pathlib.Path('/var/lib/labforge/workshop-0201')
home=pathlib.Path('/home/telegrafist')
work=home/'nachtstation'; reg=work/'stationsregister.txt'
assert os.geteuid()==0 and not home.exists() and not state.exists()
assert subprocess.run(['getent','passwd','telegrafist'],capture_output=True).returncode!=0
count=0
before_host=socket.gethostname(); before_network=subprocess.check_output(['ip','-j','-4','address','show'])

def ok(label):
    global count; count+=1; print(f'PASS {count:02d}: {label}',flush=True)

def run(cmd, **kwargs): return subprocess.run(cmd,text=True,capture_output=True,timeout=10,**kwargs)

def setup(env):
    start=time.monotonic()
    shell=pexpect.spawn('/bin/bash',[str(base/'setup.sh')],env=env,encoding='utf-8',timeout=15)
    try:
        shell.expect('Nachtstation bereit')
        startup = shell.before
        assert '\x1b[2J' in startup, repr(startup)
        shell.expect(r'telegrafist@[^\r\n]+\$ ')
        if 'Plattform-Hostname bleibt erhalten' in shell.before:
            print('TESTLIMIT: Hostname-Aenderung nicht erlaubt; tatsaechlicher Plattform-Hostname verwendet.',flush=True)
        print('Setup-Meldungen nach clear: '+shell.before.strip().replace('\r',''),flush=True)
        # Keep test assertions independent of Bash's bracketed-paste ANSI codes.
        shell.sendline("bind 'set enable-bracketed-paste off'")
        shell.expect(r'telegrafist@[^\r\n]+\$ ')
        shell.sendline('cat dienstanweisung.txt uebergabeprotokoll.txt stationsregister.txt')
        shell.expect('DIENSTANWEISUNG - SCHICHTWECHSEL')
        shell.expect('Vor Uebernahme des Nachrichtendienstes')
        shell.expect('NACHTSTATION - SCHICHTUEBERGABE')
        shell.expect('NACHTSTATION - STATIONSREGISTER')
        shell.expect(r'telegrafist@[^\r\n]+\$ ')
        for name in ('dienstanweisung.txt', 'uebergabeprotokoll.txt', 'stationsregister.txt'):
            assert (work/name).read_bytes().isascii(), name
        shell.sendline('whoami; pwd; hostname; id -u')
        shell.expect(r'\r\ntelegrafist\r\n/home/telegrafist/nachtstation\r\n([^\r\n]+)\r\n([0-9]+)\r\n')
        host,uid=shell.match.groups(); assert int(uid)>0 and host==socket.gethostname()
        shell.expect(r'telegrafist@[^\r\n]+\$ ')
        shell.sendline('exit'); shell.expect(pexpect.EOF)
        shell.close(); assert shell.exitstatus==0, shell.exitstatus
        print(f'Lokale Setup-/Shell-Runde: {time.monotonic()-start:.2f} s (keine Paketinstallation).',flush=True)
    finally:
        if shell.isalive(): shell.close(force=True)


def verify(expected, needle, label, as_user=False):
    data=reg.read_bytes() if reg.is_file() else None
    cmd=['bash',str(base/'verify.sh')]
    if as_user: cmd=['runuser','-u','telegrafist','--']+cmd
    result=run(cmd); output=result.stdout+result.stderr
    assert (result.returncode==0)==expected,(label,result.returncode,output)
    assert needle in output,(label,output)
    assert output.isascii(), (label, output)
    if data is not None: assert reg.read_bytes()==data, 'CHECK mutated register'
    ok(label)


def write(s):
    reg.write_text(s,encoding='utf-8'); account=pwd.getpwnam('telegrafist'); os.chown(reg,account.pw_uid,account.pw_gid); reg.chmod(0o644)

with tempfile.TemporaryDirectory() as d:
    env=os.environ.copy()
    env.update(LANG="C", LC_ALL="C", TERM="xterm-256color")
    if not shutil.which('nano') and args.allow_editor_shim:
        shim=pathlib.Path(d)/'nano'; shim.symlink_to('/usr/bin/vi'); os.chmod(d,0o755)
        env['PATH']=d+':'+env['PATH']; print('TESTLIMIT: Nano fehlt lokal. Nur fuer die Setup-Verfuegbarkeitspruefung wird vi als nano-Pfad bereitgestellt; keine Nano-Bedienung oder Paketinstallation getestet.',flush=True)
    try:
        setup(env); ok('Echte Foreground-Ausfuehrung und interaktive Nicht-Root-Shell mit richtigem Arbeitsverzeichnis')
        ok('Terminal-Clear vor Begruessung und Prompt im PTY')
        ok('ASCII-Arbeitsdateien trotz C-Locale korrekt dargestellt')
        assert all((work/f).is_file() for f in ('dienstanweisung.txt','uebergabeprotokoll.txt','stationsregister.txt'))
        ok('Drei Ausgangsdateien vorhanden')
        initial=reg.read_text(); verify(False,'Hostname:', 'Frischer Zustand: CHECK fehlgeschlagen')
        assert run(['runuser','-u','telegrafist','--','test','-w',str(reg)]).returncode==0
        assert run(['runuser','-u','telegrafist','--','test','-w',str(work/'uebergabeprotokoll.txt')]).returncode==0
        assert run(['runuser','-u','telegrafist','--','test','-w',str(work/'dienstanweisung.txt')]).returncode!=0
        ok('Arbeitsdokumente fuer Teilnehmer beschreibbar, Dienstanweisung direkt nur lesbar')
        links=json.loads(subprocess.check_output(['ip','-j','-4','address','show']))
        loop=next(x['ifname'] for x in links if 'LOOPBACK' in x['flags'] and any(a.get('local')=='127.0.0.1' for a in x['addr_info']))
        import ipaddress
        iface,addr=next((x['ifname'],a['local']) for x in links if 'LOOPBACK' not in x['flags'] for a in x.get('addr_info',[]) if a['family']=='inet' and not ipaddress.IPv4Address(a['local']).is_loopback)
        host=socket.gethostname()
        partial=initial.replace('Hostname: telegrafist','Hostname: '+host)
        write(partial); verify(False,'Loopback zaehlt','Teilzustand: nur Hostname korrigiert')
        valid=partial.replace('Weitere Netzwerkschnittstelle: '+loop,'Weitere Netzwerkschnittstelle: '+iface).replace('IPv4-Adresse dieser Schnittstelle: 127.0.0.1','IPv4-Adresse dieser Schnittstelle: '+addr)
        # Actually write as the participant (no root-owned replacement).
        result=run(['runuser','-u','telegrafist','--','/bin/bash','-c','cat > "$1"','bash',str(reg)],input=valid)
        assert result.returncode==0,result.stderr
        ok('Teilnehmerkonto schreibt Register ohne erhoehte Rechte')
        # Guided learning artifact also editable by the participant.
        result=run(['runuser','-u','telegrafist','--','/bin/bash','-c','cat > "$1"','bash',str(work/'uebergabeprotokoll.txt')],input=f'NACHTSTATION - SCHICHTUEBERGABE\n\nRechnername: {host}\n\nLokale Loopback-Adresse: 127.0.0.1\n')
        assert result.returncode==0,result.stderr
        assert f'Rechnername: {host}' in (work/'uebergabeprotokoll.txt').read_text()
        ok('Gefuehrtes Uebergabeprotokoll tatsaechlich als Teilnehmer bearbeitbar')
        verify(True,'CHECK erfolgreich','Vollstaendig korrekter Live-Zustand (Root-Pruefaufruf)')
        verify(True,'CHECK erfolgreich','Wiederholung: Datei unveraendert')
        verify(True,'CHECK erfolgreich','CHECK direkt unter Teilnehmerkonto',as_user=True)
        write(valid.replace('IPv4-Adresse dieser Schnittstelle: '+addr,'IPv4-Adresse dieser Schnittstelle: 192.0.2.254')); verify(False,'gehoert nicht','Falsche Live-Adresse')
        write(valid.replace('Weitere Netzwerkschnittstelle: '+iface,'Weitere Netzwerkschnittstelle: xyz-no-if')); verify(False,'nicht vorhanden','Unbekannte Schnittstelle')
        write(valid.replace('IPv4-Adresse dieser Schnittstelle: '+addr,'IPv4-Adresse dieser Schnittstelle: '+addr+'/24')); verify(False,'ohne /Praefix','Adresse mit Praefix abgelehnt')
        write(valid+'\nHostname: '+host+'\n'); verify(False,'mehrfach','Doppeltes Feld')
        write('\n'.join(reversed(valid.splitlines()))+'\n'); verify(True,'CHECK erfolgreich','Alternative Feldreihenfolge')
        reg.unlink(); verify(False,'fehlt','Fehlende Datei')
        write(valid); before=reg.read_bytes(); setup(env); assert reg.read_bytes()==before; verify(True,'CHECK erfolgreich','Erneuter Setup-Aufruf erhaelt Fortschritt')
        assert socket.gethostname() in (before_host,'nachtstation'), 'unexpected hostname'
        # JSON may contain lifetime counters, compare stable address pairs instead.
        def stable(raw): return [(x['ifname'],[(a.get('family'),a.get('local'),a.get('prefixlen')) for a in x.get('addr_info',[])]) for x in json.loads(raw)]
        assert stable(before_network)==stable(subprocess.check_output(['ip','-j','-4','address','show']))
        ok('Netzwerkschnittstellen und Adressen unveraendert')
        # Local clean reset simulates new account/home; not actual platform reset.
        result=run(['userdel','-r','telegrafist']); assert result.returncode==0,result.stderr
        shutil.rmtree(state); setup(env); assert reg.read_text()==initial
        verify(False,'Hostname:','Lokaler frischer Neuaufbau stellt fehlerhafte Vorlage wieder her')
        print(f'ERGEBNIS: {count} lokale Integrationspruefungen bestanden.',flush=True)
    finally:
        if home.exists() and run(['getent','passwd','telegrafist']).returncode==0:
            print('Cleanup: '+run(['userdel','-r','telegrafist']).stderr.strip(),flush=True)
        if state.exists(): shutil.rmtree(state)
        if socket.gethostname()!=before_host:
            restore=run(['hostname',before_host]); assert restore.returncode==0,restore.stderr
