#!/usr/bin/env python3
import sys
import numpy as np
import nibabel as nib

ref_path, mov_path = sys.argv[1], sys.argv[2]

# seuils : assez larges pour absorber le float32, assez serrés pour attraper un vrai décalage
TOL_TRANSLATION = 1e-3   # mm, sur l'origine
TOL_ROTATION    = 1e-4   # sur les termes de la 3x3 (sans dimension)

ref = nib.load(ref_path)
mov = nib.load(mov_path)

# 1) mêmes dimensions
if ref.shape != mov.shape:
    sys.exit(f"ECHEC: dimensions differentes {ref.shape} vs {mov.shape}")

A_ref = ref.affine
A_mov = mov.affine

R_ref, t_ref = A_ref[:3, :3], A_ref[:3, 3]
R_mov, t_mov = A_mov[:3, :3], A_mov[:3, 3]

d_rot = np.abs(R_ref - R_mov).max()
d_trans = np.abs(t_ref - t_mov).max()

print(f"ecart max rotation/scale : {d_rot:.3e}")
print(f"ecart max translation    : {d_trans:.3e} mm")

if d_rot > TOL_ROTATION or d_trans > TOL_TRANSLATION:
    sys.exit(
        "ECHEC: desalignement reel (au-dela de l'arrondi float32). "
        "Ne pas copier l'affine — verifier le recalage / la reference."
    )

print("OK: ecart compatible avec un arrondi float32 -> copie d'affine autorisee")