#!/usr/bin/env python3

import json
import sys
from pathlib import Path

import yaml

# board paths whose images replace those of another path offering the same hardware name
PREFERRED: dict[str, set[str]] = {
    'broadcom/bcm2836': {'broadcom/bcm2837'},
    'amlogic/s905/tvbox': {'amlogic/s905/p201', 'amlogic/s905/minix-neo-u1'},
    'rockchip/rk3326/rk3326': {'rockchip/rk3326/mainline'},
}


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


def get_preferred(board1: dict[str, str], board2: dict[str, str]) -> dict[str, str] | None:
    if board2['path'] in PREFERRED.get(board1['path'], set()):
        return board2
    if board1['path'] in PREFERRED.get(board2['path'], set()):
        return board1
    return None


images_infos = list(Path('board').rglob('image.infos'))
genimages = list(Path('board').rglob('genimage.cfg'))

# check 1-1 between image.infos and genimage.cfg
images_infos_dirs = {path.parent for path in images_infos}
genimages_dirs = {path.parent for path in genimages}

for path in sorted(images_infos_dirs - genimages_dirs):
    print(f'ERROR: image.infos without genimage.cfg ({path})', file=sys.stderr)
for path in sorted(genimages_dirs - images_infos_dirs):
    print(f'ERROR: genimage.cfg without image.infos ({path})', file=sys.stderr)

# keep one board per hardware name
boards_by_name: dict[str, dict[str, str]] = {}
for images_info in images_infos:
    for board in images_info_to_boards(images_info):
        existing = boards_by_name.get(board['name'])
        if existing is None:
            boards_by_name[board['name']] = board
            continue
        preferred = get_preferred(board, existing)
        if preferred is None:
            print(f'ERROR: duplicated image for ({board["name"]}: {board["path"]}, {existing["path"]})', file=sys.stderr)
        else:
            print(f'WARNING: duplicated image for ({board["name"]}: {board["path"]}, {existing["path"]}) : choose {preferred["path"]}', file=sys.stderr)
            boards_by_name[board['name']] = preferred

boards = list(boards_by_name.values())
for board_id, board in enumerate(boards, start=1):
    board['id'] = board_id

print(json.dumps({'boards': boards}, indent=2))
