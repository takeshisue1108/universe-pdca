from forecast08 import data,event,np
# Pool templates for the decision layer only. Compare both rules on a second panel.
for mode in ['log','ZA']:
    default,Y=data(6,mode)
    def posterior(L,T):
        return (L@event(T))/L.sum(1)
    p=posterior(default[.5],Y)
    E=[];m=[];E0=[];m0=[]
    for seed in range(8,16):
        D,T=data(seed,mode)
        E0.append(D[0]@event(T));m0.append(D[0].sum(1))
        E.append(D[.5]@event(T));m.append(D[.5].sum(1))
    q0=np.sum(E0,0)/np.sum(m0,0)
    print(mode,"fraction of pooled count vectors acting",np.mean(q0>.4))
    q=np.sum(E,0)/np.sum(m,0)
    print(mode,"pooled early act vectors",np.sum(q>.4))
    score2=[]
    for seed in range(32,40):
        D,T=data(seed,mode)
        def loss(L,p):
            return np.where(p>.4,.4*L.sum(1),L@event(T)).sum()/len(T)
        score2.append([loss(D[0],posterior(default[0],Y)),loss(D[.5],p),loss(D[.5],q),loss(D[0],q0)])
    z=np.array(score2)
    print('second panel .4',mode,'base/early/early pooled/base pooled',z,z.mean(0),'wins vs both',(z[:,2,None]<z[:,[0,1,3]]).sum(0))
