# Third-party assets and licences

| Asset | Used for | Source | Licence | Commercial use |
|---|---|---|---|---|
| MakeHuman base mesh (`base.obj`) | every character's body and eyes | github.com/makehumancommunity/makehuman | CC0 1.0 | yes, no attribution required |
| MakeHuman shape targets (`targets/`) | men, women, builds, faces | same | CC0 1.0 | yes |
| MakeHuman default rig and weights | skinning | same | CC0 1.0 | yes |

The exact commit is in `makehuman/COMMIT`; the licence text is `makehuman/LICENSE.ASSETS.md`
(`makehuman/LICENSE.md` section C says which files it covers).
MakeHuman's program code is AGPL. None of it is copied or used here; only the data files above are read,
by `tools/make_people.py`, which produces `src/peopledata.js`.

Clothing, hair, shoes, accessories, skeleton poses and animation are made by this project.
