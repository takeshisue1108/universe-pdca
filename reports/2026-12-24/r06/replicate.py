"""Extra independent template banks. Run after field.py or directly."""
import field as f
import numpy as np
D=[]
for seed in range(8,16):
    ensemble=tuple(np.vstack(x) for x in zip(f.fields(seed,.65),f.fields(seed,.85)))
    T=f.targets(ensemble)
    a,b=f.evidence(ensemble[1])
    w=f.weights(a,b)/len(T)
    m=f.mu
    loss=(w@(T**2)-2*(w@T)*m+w.sum(-1)[...,None]*m**2)
    J=loss.reshape(125,17,5,2,16).mean(-1).sum(2)
    R=np.sqrt([J.sum(0).mean(0),J[:,f.fixed].sum(0),J[np.arange(125),f.adapt].sum(0)])
    D.append(R)
    print('replicate',seed,R.ravel())
D=np.array(D)
print("bank means",D.mean(0))
print("wins over random and fixed", (D[:,2:3,:]<D[:,:2,:]).sum(0))
