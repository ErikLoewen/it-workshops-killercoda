#!/usr/bin/env python3
"""Tests of the exact Python code in verify.sh (fixtures plus one live network read)."""
import pathlib
import tempfile
import unittest
import os

ROOT = pathlib.Path(__file__).resolve().parents[1]
source = (ROOT / 'verify.sh').read_text(encoding='utf-8')
body = source.split("<<'PY_VERIFY'\n", 1)[1].rsplit('\nPY_VERIFY\n', 1)[0]
module = {'__name__': 'verify_tested'}
exec(compile(body, 'verify.sh:PY_VERIFY', 'exec'), module)


def link(name, *addresses, loop=False):
    return {'ifname': name, 'flags': ['LOOPBACK'] if loop else ['BROADCAST'],
            'addr_info': [{'family': 'inet', 'local': address} for address in addresses]}


class VerifyTests(unittest.TestCase):
    def setUp(self):
        self.links = [link('looptest', '127.0.0.1', loop=True),
                      link('ens3', '10.0.2.15', '10.0.2.16'),
                      link('lan2', '192.0.2.26', '127.2.0.1'),
                      link('empty0'), link('extra-lo', '127.0.0.2', loop=True)]
        self.network = module['network_sets'](self.links)
        self.values = dict(zip(module['FIELDS'], ('telegrafist', 'nachtstation', 'looptest',
                                                 '127.0.0.1', 'ens3', '10.0.2.15')))

    def text(self, **overrides):
        values = self.values | overrides
        return '\n'.join(f'{key}: {value}' for key, value in values.items()) + '\n'

    def check(self, text=None):
        return module['evaluate'](self.text() if text is None else text, 'telegrafist', 'nachtstation', self.network)

    def error(self, field, value, needle):
        errors = self.check(self.text(**{field: value}))
        self.assertTrue(any(needle in error for error in errors), errors)

    def test_correct(self): self.assertEqual(self.check(), [])
    def test_alternate_interface(self): self.assertEqual(self.check(self.text(**{'Weitere Netzwerkschnittstelle': 'lan2', 'IPv4-Adresse dieser Schnittstelle': '192.0.2.26'})), [])
    def test_second_address_same_interface(self): self.assertEqual(self.check(self.text(**{'IPv4-Adresse dieser Schnittstelle': '10.0.2.16'})), [])
    def test_mismatched_address(self): self.error('IPv4-Adresse dieser Schnittstelle', '192.0.2.26', 'gehoert nicht')
    def test_unassigned_address(self): self.error('IPv4-Adresse dieser Schnittstelle', '192.0.2.27', 'gehoert nicht')
    def test_bad_user(self): self.error('Benutzername', 'root', 'whoami')
    def test_bad_host(self): self.error('Hostname', 'telegrafist', 'hostname')
    def test_bad_loop_if(self): self.error('Loopback-Schnittstelle', 'ens3', 'Loopback-Schnittstelle')
    def test_other_loop_without_canonical_address(self): self.error('Loopback-Schnittstelle', 'extra-lo', 'Loopback-Schnittstelle')
    def test_bad_loop_ip(self): self.error('Loopback-Adresse', '127.0.0.2', 'Loopback-Adresse')
    def test_loop_prefix(self): self.error('Loopback-Adresse', '127.0.0.1/8', 'ohne Praefix')
    def test_loop_as_other(self): self.error('Weitere Netzwerkschnittstelle', 'looptest', 'Loopback zaehlt')
    def test_noncanonical_loop_as_other(self): self.error('Weitere Netzwerkschnittstelle', 'extra-lo', 'Loopback zaehlt')
    def test_unknown_interface(self): self.error('Weitere Netzwerkschnittstelle', 'xyz', 'nicht vorhanden')
    def test_at_suffix(self): self.error('Weitere Netzwerkschnittstelle', 'ens3@if5', 'ohne @-Zusatz')
    def test_empty_interface(self): self.error('Weitere Netzwerkschnittstelle', 'empty0', 'keine geeignete')
    def test_loop_ip_as_other(self): self.error('IPv4-Adresse dieser Schnittstelle', '127.0.0.1', 'Loopback-Adresse')
    def test_entire_loopback_range(self): self.error('IPv4-Adresse dieser Schnittstelle', '127.2.0.1', 'Loopback-Adresse')
    def test_ipv6(self): self.error('IPv4-Adresse dieser Schnittstelle', '::1', 'IPv4-Adresse ohne')
    def test_invalid_ipv4(self): self.error('IPv4-Adresse dieser Schnittstelle', '192.0.2.256', 'IPv4-Adresse ohne')
    def test_prefix(self): self.error('IPv4-Adresse dieser Schnittstelle', '10.0.2.15/24', 'ohne /Praefix')
    def test_empty_field(self): self.error('Hostname', '', 'Pflichtfeld leer')
    def test_missing_field(self): self.assertTrue(any('Pflichtfeld fehlt: Hostname' in e for e in self.check(self.text().replace('Hostname: nachtstation\n',''))))
    def test_duplicate_field(self): self.assertTrue(any('mehrfach vorhanden' in e for e in self.check(self.text() + 'Hostname: nachtstation\n')))
    def test_reordered_fields(self): self.assertEqual(self.check('\n'.join(reversed(self.text().splitlines()))), [])
    def test_whitespace_and_crlf(self): self.assertEqual(self.check('\r\n'.join(f'  {k} :\t {v}  ' for k,v in self.values.items())), [])
    def test_title_and_extra_lines(self): self.assertEqual(self.check('STATIONSREGISTER\nNotiz: Nebel\n\n'+self.text()), [])
    def test_wrong_case_field(self): self.assertTrue(any('Pflichtfeld fehlt: Hostname' in e for e in self.check(self.text().replace('Hostname:', 'hostname:'))))
    def test_fresh_register(self): self.assertEqual(len(self.check(self.text(**{'Hostname':'telegrafist','Weitere Netzwerkschnittstelle':'looptest','IPv4-Adresse dieser Schnittstelle':'127.0.0.1'}))), 3)
    def test_no_loopback(self):
        with self.assertRaises(ValueError): module['network_sets']([link('ens3','10.0.2.15')])
    def test_no_other(self):
        with self.assertRaises(ValueError): module['network_sets']([link('lo','127.0.0.1',loop=True),link('ens3','127.2.0.1')])
    def test_wrong_loopback_flag(self):
        with self.assertRaises(ValueError): module['network_sets']([link('lo','127.0.0.1'),link('ens3','10.0.2.15')])
    def test_noncanonical_loopback_name(self): self.assertIn('looptest', self.network[2])
    def test_ipv6_ignored(self):
        links = self.links + [{'ifname':'v6only','flags':[],'addr_info':[{'family':'inet6','local':'::1'}]}]
        self.assertFalse(any(n == 'v6only' for n,a in module['network_sets'](links)[3]))
    def test_current_live_network(self): self.assertTrue(module['read_network']()[3])
    def test_read_valid(self):
        with tempfile.TemporaryDirectory() as d:
            path=pathlib.Path(d)/'register'; path.write_text(self.text(),encoding='utf-8')
            self.assertEqual(module['read_register'](path), self.text())
    def test_missing_file(self):
        with tempfile.TemporaryDirectory() as d:
            with self.assertRaises(FileNotFoundError): module['read_register'](pathlib.Path(d)/'missing')
    def test_invalid_utf8(self):
        with tempfile.TemporaryDirectory() as d:
            path=pathlib.Path(d)/'register'; path.write_bytes(b'\xff')
            with self.assertRaises(UnicodeDecodeError): module['read_register'](path)
    def test_oversize(self):
        with tempfile.TemporaryDirectory() as d:
            path=pathlib.Path(d)/'register'; path.write_bytes(b'a'*(module['MAX_BYTES']+1))
            with self.assertRaises(ValueError): module['read_register'](path)
    def test_fifo_nonblocking(self):
        with tempfile.TemporaryDirectory() as d:
            path=pathlib.Path(d)/'fifo'; os.mkfifo(path)
            with self.assertRaises(ValueError): module['read_register'](path)
    def test_directory_rejected(self):
        with tempfile.TemporaryDirectory() as d:
            with self.assertRaises(ValueError): module['read_register'](pathlib.Path(d))


if __name__ == '__main__': unittest.main(verbosity=2)
