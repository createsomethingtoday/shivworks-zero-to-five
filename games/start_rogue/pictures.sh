# Paints the furniture of the crypt again: models of the library and of models/, small, seen from the front and above. Another model or another size: change a line and run it.
# sh games/start_rogue/pictures.sh
to=games/start_rogue/assets
paint() { tools/bones model view "$1" --view "$3" --size "$4" --transparent --save "$to/$2.png"; }
paint library/models/chest.txt chest "0 38" 26
paint library/models/potion.txt potion "0 30" 18
paint library/models/old_key.txt key "40 70" 20
paint library/models/barrel.txt barrel "0 38" 24
paint library/models/wall_torch.txt torch "0 20" 26
paint games/start_rogue/models/crown.txt crown "15 30" 24
paint games/start_rogue/models/altar.txt altar "0 38" 34
