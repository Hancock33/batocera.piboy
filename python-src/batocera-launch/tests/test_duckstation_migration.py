from __future__ import annotations

from typing import TYPE_CHECKING

from batocera_launch.emulators import duckstation

if TYPE_CHECKING:
    from pathlib import Path

    import pytest


def _write(path: Path, data: str, /) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(data)


def test_old_saves_are_copied_once(monkeypatch: pytest.MonkeyPatch, tmp_path: Path) -> None:
    saves = tmp_path / 'saves'
    cheats = tmp_path / 'cheats'
    monkeypatch.setattr(duckstation, 'SAVES', saves)
    monkeypatch.setattr(duckstation, 'CHEATS', cheats)

    for name in ('shared_card_1.mcd', 'SLUS-00001_1.sav', 'SLUS-00001_resume.sav', 'other.sav', 'game.srm'):
        _write(saves / 'psx' / name, 'old')
    _write(cheats / 'psx' / 'SLUS-00001.cht', 'old')
    _write(saves / 'duckstation' / 'SLUS-00001_resume.sav', 'new')

    duckstation._migrate_saves()

    new = saves / 'duckstation'
    assert (new / 'memcards' / 'shared_card_1.mcd').read_text() == 'old'
    assert (new / 'SLUS-00001_1.sav').read_text() == 'old'
    assert (new / 'SLUS-00001_resume.sav').read_text() == 'new'
    assert not (new / 'other.sav').exists()
    assert not (new / 'game.srm').exists()
    assert (cheats / 'duckstation' / 'SLUS-00001.cht').read_text() == 'old'
    assert (saves / 'psx' / 'shared_card_1.mcd').exists()

    # a file deleted afterwards stays deleted
    (new / 'SLUS-00001_1.sav').unlink()
    duckstation._migrate_saves()
    assert not (new / 'SLUS-00001_1.sav').exists()
