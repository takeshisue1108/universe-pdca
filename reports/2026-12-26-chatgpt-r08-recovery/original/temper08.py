from noisy08 import np,w,weights,X,dist
# Three sources, 27 copies each after four rounds in a triangle.
# Each genuine record arrives once. A false fresh tag admits an extra copy.
rng=np.random.default_rng(7)
S=3000
true=rng.choice(len(w),S,p=weights)
data=[np.abs(((X[true,:24]>>p)&1)-(rng.random((S,24))<.2)) for p in range(3)]
votes=rng.random((S,3,26,3))<.1
mult=[np.ones((S,3)),1+votes[:,:,:,0].sum(2),1+(votes.sum(3)>=2).sum(2),np.full((S,3),27)]
# Scale the likelihood increments without needing to identify a source at inference time.
for counts in [mult[1]/3.6, mult[2]/1.728]:
    hits=[];confidence=[];bits=[]
    for j in range(0,S,100):
        sl=slice(j,j+100)
        ll=np.log(weights)-np.log(4)*sum(counts[sl,p,None]*dist(data[p][sl],(X[:,:24]>>p)&1) for p in range(3))
        ll-=ll.max(1,keepdims=True)
        Z=np.exp(ll).sum(1)
        hits.extend(ll.argmax(1)==true[sl])
        confidence.extend(1/Z)
        bits.extend(np.log2(Z)-ll[np.arange(100),true[sl]]/np.log(2))
    gap=np.array(confidence)-np.array(hits)
    print('tags counts,actual,claim,gap,1.96SE,bits',counts.mean(),np.mean(hits),np.mean(confidence),gap.mean(),1.96*gap.std(ddof=1)/S**.5,np.mean(bits))
