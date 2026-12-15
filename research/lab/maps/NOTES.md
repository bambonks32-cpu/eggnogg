# maps agent notes (instance 6)

- gen_trainer_test.py trainer_test -> package; loads first try (registered, map script active).
- scripts/ : m01_probe (API dump), m02_features (targets, spring, door, exit), common.lua (map.state reader from blob).
- Established (m01/m02): installed 2.1.2 map API names == repo source names. mod.content.find_tile("map.trainer_test:target") finds map tiles -> detection. interop has nothing for maps.
  map.tick advances under simulate_ticks. lab.reset (apply_full_state_blob) restores map.state and entities (door back).
  Sword target works (sprite green). Door entity (entities.json solid) blocks player, entity.remove opens it.
  Exit to small room: player stays at x=1528 even when unlocked -> no leader (leader nil). Test with a leader next.
  map input up/down: lab "left+up" read as 24 by map (left+down?) -> check.
- Next: m03 leader + exits + vertical connection, camera per chamber, commands via P2 channel.
