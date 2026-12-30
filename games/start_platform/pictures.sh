# Paints what stands on the ridge again: models of the library and of models/, small, seen from the side. Another model or another size: change a line and run it.
# sh games/start_platform/pictures.sh
to=games/start_platform/assets
paint() { tools/bones model view "$1" --view "$3" --size "$4" ${5:+--with "$5"} --transparent --save "$to/$2.png"; }
paint games/start_platform/models/oak.txt oak "10 8" 96
paint library/models/sunflower.txt sunflower "0 8" 40
paint library/models/pine_tree.txt pine "10 6" 104 "tiers=7"
paint library/models/tree_stump.txt stump "15 14" 30
paint library/models/boulders.txt boulders "20 10" 46
paint games/start_platform/models/bell.txt bell "25 8" 52
paint games/start_platform/models/cairn.txt cairn "0 8" 78
paint library/models/apple.txt apple "15 15" 20
