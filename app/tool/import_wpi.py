"""Build the offline PortWise directory from NGA Publication 150 and GeoNames.

Run from app/ with Python 3.11+. See docs/data-providers.md for inputs.
Never fetch a URL from the spreadsheet or use a LOCODE prefix for dispatch.
"""
import argparse
import csv
import hashlib
import io
import json
import math
import re
from collections import Counter, defaultdict
from pathlib import Path
from zipfile import ZipFile

HERE = Path(__file__).resolve().parent
FLAGS = (
    'Medical Facilities', 'Supplies - Potable Water', 'Supplies - Provisions',
    'Communications - Airport', 'Communications - Rail', 'Communications - Radio',
    'Garbage Disposal', 'Services - Electricity', 'Supplies - Fuel Oil',
    'Supplies - Diesel Oil', 'Pilotage - Available', 'Tugs - Assistance',
)
# Territories with special treatment or mismatches between WPI region and country.
TERRITORIES = {11380: ('BL', 'Saint Barthélemy'), 56325: ('UM', 'Johnston Atoll')}
ISLANDS = {'Johnston Atoll': 'Pacific/Honolulu', 'Midway Islands': 'Pacific/Midway',
           'Wake Island': 'Pacific/Wake'}
# These two numbers refer to different facilities, so qualify both by LOCODE.
COLLISIONS = {46135, 48277}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def coordinates(lat, lon):
    lat, lon = float(lat), float(lon)
    require(-90 <= lat <= 90 and -180 <= lon <= 180 and (lat or lon), (lat, lon))
    return round(lat, 7), round(lon, 7)


def read_wpi(path):
    with ZipFile(path) as archive:
        info = archive.getinfo('UpdatedPub150.csv')
        require(info.file_size <= 30_000_000, 'Unexpected CSV size')
        raw = archive.read(info)
    rows = csv.DictReader(io.StringIO(raw.decode('utf-8-sig')))
    columns = rows.fieldnames
    require(len(columns) == len(set(columns)) and set(FLAGS) <= set(columns), columns)
    out = []
    for record in rows:
        require(None not in record and None not in record.values(), rows.line_num)
        r = {k: v.strip() for k, v in record.items()}
        num = float(r['World Port Index Number'])
        require(num.is_integer() and num > 0 and r['Main Port Name'], rows.line_num)
        r['number'] = int(num)
        r['position'] = coordinates(r['Latitude'], r['Longitude'])
        r['locode'] = r['UN/LOCODE'].replace(' ', '')
        out.append(r)
    return out, hashlib.sha256(raw).hexdigest(), '%04d-%02d-%02d' % info.date_time[:3]


def combine_iceland(rows):
    # Two spellings at a single site. Preserve both, omit conflicting values.
    same = [r for r in rows if r['number'] == 400]
    if len(same) < 2:
        return
    require(len(same) == 2 and all(r['locode'] == 'ISSEY' for r in same)
            and math.dist(*(r['position'] for r in same)) < 0.00001, 'Review WPI 400')
    first, other = sorted(same, key=lambda r: r['Main Port Name'])
    first['Alternate Port Name'] = other['Main Port Name']
    for column in (*FLAGS, 'Harbor Type', 'Harbor Size', 'World Water Body'):
        choices = {r[column] for r in same} - {'', 'Unknown'}
        first[column] = choices.pop() if len(choices) == 1 else 'Unknown'
    rows.remove(other)


def city_zones(path):
    # Only consult cities in the port's own country. Use a latitude index.
    city = defaultdict(list)
    zones = defaultdict(set)
    with ZipFile(path) as archive, archive.open('cities500.txt') as lines:
        for line in lines:
            fields = line.decode('utf8').split('\t')
            code, zone = fields[8], fields[17]
            if not zone:
                continue
            y, x = float(fields[4]), float(fields[5])
            zones[code].add(zone)
            city[code, math.floor(y)].append((y, x, zone))

    def pick(code, country, lat, lon):
        if country in ISLANDS:
            return ISLANDS[country]
        if code == 'AQ':
            return None
        if len(zones[code]) == 1:
            return next(iter(zones[code]))
        scale = math.cos(math.radians(lat))
        best, result = 1.35, None
        for band in range(math.floor(lat) - 2, math.floor(lat) + 3):
            for y, x, zone in city[code, band]:
                distance = math.hypot(y-lat, ((x-lon+180) % 360 - 180)*scale)
                if distance < best:
                    best, result = distance, zone
        return result
    return pick


def dart(value):
    if value is None:
        return 'null'
    if not isinstance(value, str):
        return str(value)
    require(not any(ord(c) < 32 for c in value), repr(value))
    return json.dumps(value, ensure_ascii=False).replace('$', r'\$')


def build(args):
    rows, checksum, date = read_wpi(args.wpi)
    combine_iceland(rows)
    with (HERE / 'wpi_countries.csv').open(encoding='utf8') as f:
        countries = {r['wpi_country']: r['iso2'] for r in csv.DictReader(f)}
    with (HERE / 'port_keys.csv').open(encoding='utf8') as f:
        legacy = {r['wpi']: r for r in csv.DictReader(f)}
    by_id = Counter(r['number'] for r in rows)
    require({n for n, count in by_id.items() if count > 1} == COLLISIONS,
            'Review changed WPI identifiers before importing')
    pick_zone = city_zones(args.cities)
    missing = Counter()
    skipped = []
    records = []
    for row in rows:
        num = row['number']
        country = row['Country Code']
        iso, country = TERRITORIES.get(num, (countries[country], country))
        locode = row['locode']
        if not re.fullmatch(iso + '[A-Z0-9]{3}', locode):
            if locode:
                skipped.append((num, locode))
            locode = None
        name = main = row['Main Port Name']
        lat, lon = row['position']
        old = legacy.pop(str(num), None)
        if old:
            key, name, zone = old['key'], old['display_name'], old['zone']
            require(key.startswith(iso), (num, key, iso))
        else:
            key = 'WPI-' + str(num)
            if num in COLLISIONS:
                require(locode, 'Missing terminal identifier')
                key += '-' + locode
            zone = pick_zone(iso, country, lat, lon)
        if not zone:
            missing[country] += 1
        alias = row['Alternate Port Name']
        if alias in (name, main):
            alias = ''
        services = ''.join({'Yes':'Y','No':'N','Unknown':'?','':'?'}[row[k]] for k in FLAGS)
        record = [key, name, country, zone, lat, lon, iso, num, locode,
                  main if main != name else '', alias, row['World Water Body'],
                  row['Harbor Type'], row['Harbor Size'], services]
        records.append(record)
    # The earlier Shanghai area was a separate offshore point. Keep it intact.
    area = legacy.pop('')
    require(not legacy, f'Missing old keys: {legacy}')
    records.append([area['key'], area['display_name'], 'China', area['zone'],
                    float(area['fallback_lat']), float(area['fallback_lon']),
                    'CN', None, area['key'], '', '', '', '', '', '?'*len(FLAGS)])
    require(len({p[0] for p in records}) == len(records), 'Duplicate saved key')
    records.sort(key=lambda p: (p[1].casefold(), p[2], p[0]))
    data = [
        '// Generated by tool/import_wpi.py. NGA Publication 150 and GeoNames.',
        '// UpdatedPub150.csv SHA-256 ' + checksum,
        '// dart format off',
        "part of 'port_directory.dart';",
        f"const wpiArchiveDate = '{date}';",
        'const portDirectory = <Port>[',
        *('  Port(' + ','.join(map(dart, row)) + '),' for row in records),
        '];', '// dart format on', '',
    ]
    args.out.write_text('\n'.join(data), encoding='utf8')
    print(f'{len(rows)} WPI sites plus one legacy area. Unknown zones: {missing}')
    print('Omitted incomplete or conflicting LOCODEs:', skipped)


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('wpi', type=Path)
    parser.add_argument('cities', type=Path)
    parser.add_argument('--out', type=Path, default=HERE.parent/'lib/features/ports/data/world_ports.g.dart')
    build(parser.parse_args())
