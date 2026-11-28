#!/usr/bin/env python3

import json
from pathlib import Path

import yaml


def images_info_to_boards(filepath: Path) -> list[dict[str, str]]:
    data = yaml.safe_load(filepath.read_text(encoding='utf-8'))

    if not data['images']:
        raise Exception('no image found for infos file')

    board_path = filepath.relative_to('board/batocera').parent
    boards = []
    for image in data['images']:
        if not image['hardwares']:
            raise Exception('no hardware found for board')
        for hardware in image['hardwares']:
            boards.append({
                'arch': f'{image["name"]}',
                'path': f'{board_path}',
                'family': f'{image["family"]}',
                'name': f'{hardware["name"]}',
                'vendor': f'{hardware["vendor"]}',
                'type': f'{hardware["type"]}',
            })
    return boards


images_infos = list(Path('board').rglob('image.infos'))
genimages = list(Path('board').rglob('genimage.cfg'))

# check 1-1 between image.infos and genimage.cfg
images_infos_dirs = {path.parent for path in images_infos}
genimages_dirs = {path.parent for path in genimages}

for path in sorted(images_infos_dirs - genimages_dirs):
    print(f'image.infos without genimage.cfg ({path})')
for path in sorted(genimages_dirs - images_infos_dirs):
    print(f'genimage.cfg without image.infos ({path})')

boards = []
for images_info in images_infos:
    boards.extend(images_info_to_boards(images_info))

for board_id, board in enumerate(boards, start=1):
    board['id'] = board_id

print(json.dumps({'boards': boards}, indent=2))
