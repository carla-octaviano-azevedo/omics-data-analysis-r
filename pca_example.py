"""Python adaptation of a multigroup scientific PCA figure, using synthetic counts.

The covariance-ellipse construction, dual colour/shape encoding, and variance
axis labels are adapted from a local PCA plotting workflow with AI assistance.
No original research data, preprocessing settings, or sample information enter
this example. Log1p is used for this demonstration, not as a DESeq2 replacement.
"""
import csv
from pathlib import Path
import numpy as np
import matplotlib.pyplot as plt
from matplotlib.lines import Line2D
from matplotlib.colors import to_rgba

BASE = Path(__file__).resolve().parent
RNG = np.random.default_rng(83)
GROUPS = ["Group A", "Group B", "Group C", "Group D"]
CATEGORY = ["Category 1", "Category 2"]
COLORS = dict(zip(GROUPS, ["#2786BA", "#D477AE", "#20AA8B", "#EC9F19"]))
SHAPES = {"Category 1": "^", "Category 2": "o"}

def simulated_counts():
    """Independently generated arbitrary counts; no biological interpretation."""
    n_features = 85
    baseline = RNG.uniform(2.6, 4.5, n_features)
    weights1 = RNG.normal(0, .6, n_features)
    weights2 = RNG.normal(0, .48, n_features)
    weights3 = RNG.normal(0, .30, n_features)
    artificial_centres = [(-.8,.4),(.3,1.4),(1.0,-.5),(-1.2,-1.0)]
    values, records = [], []
    for ci, category in enumerate(CATEGORY):
        for gi, group in enumerate(GROUPS):
            for replicate in range(1, 6):
                u,v = artificial_centres[gi]
                latent = (ci-0.5)*2.25 + RNG.normal(0,.17)
                means = np.exp(baseline + latent*weights1 +
                               (u+RNG.normal(0,.21))*weights2 +
                               (v+RNG.normal(0,.25))*weights3)
                counts = RNG.poisson(means)
                values.append(counts)
                records.append((f"demo_{len(records)+1:02}",category,group,replicate))
    return np.array(values), records

def pca_scores(counts):
    """Compute PCA of centered log1p synthetic counts with SVD."""
    transformed = np.log1p(counts)
    centred = transformed - transformed.mean(axis=0)
    u, singular, _ = np.linalg.svd(centred, full_matrices=False)
    variance = 100 * singular**2 / np.sum(singular**2)
    return u[:, :2] * singular[:2], variance[:2]

def ellipse_polygon(points, minimum_axis, scale=1.4, n=180):
    """Covariance ellipse for visual grouping, not a confidence interval."""
    centre = points.mean(axis=0)
    covariance = np.cov(points.T)
    eigenvalues, eigenvectors = np.linalg.eigh(covariance)
    radii = np.sqrt(np.maximum(eigenvalues, minimum_axis**2))
    angles = np.linspace(0, 2*np.pi, n)
    circle = np.vstack((np.cos(angles), np.sin(angles)))
    return (centre[:,None] + scale*eigenvectors @ np.diag(radii) @ circle).T

def main():
    counts, records = simulated_counts()
    assert np.isfinite(counts).all() and (counts >= 0).all()
    scores, variance = pca_scores(counts)
    assert np.isfinite(scores).all() and 0 < variance.sum() <= 100
    # Share the reproducible fictional input and sample labels; no actual IDs.
    with (BASE/"synthetic_pca_counts.csv").open("w",newline="") as f:
        writer=csv.writer(f)
        writer.writerow(["sample","category","group","replicate"]+
                        [f"feature_{i+1:03}" for i in range(counts.shape[1])])
        writer.writerows([list(row)+list(values) for row,values in zip(records,counts)])
    fig, ax = plt.subplots(figsize=(8,6), facecolor="white")
    fig.subplots_adjust(left=.115,right=.74,bottom=.13,top=.85)
    fig.suptitle("Principal component analysis", fontsize=17, fontweight="bold", y=.965)
    fig.text(.5,.912,"SYNTHETIC COUNTS • illustrative groups and categories",
             color="#596773",fontsize=10,ha="center")
    minimum_axis = max(np.ptp(scores[:,0]),np.ptp(scores[:,1]))*.026
    labels = np.asarray(records,dtype=object)
    for category in CATEGORY:
        for group in GROUPS:
            mask = (labels[:,1]==category)&(labels[:,2]==group)
            points=scores[mask]
            assert len(points)>=3
            poly=ellipse_polygon(points,minimum_axis)
            ax.fill(poly[:,0],poly[:,1],facecolor=to_rgba(COLORS[group],.20),
                    edgecolor=COLORS[group],linewidth=1.5,zorder=2)
            ax.scatter(points[:,0],points[:,1],color=COLORS[group],marker=SHAPES[category],
                       s=65,alpha=.90,edgecolors="white",linewidths=.45,zorder=3)
    ax.set(xlabel=f"PC1: {variance[0]:.1f}% variance",
           ylabel=f"PC2: {variance[1]:.1f}% variance")
    ax.set_axisbelow(True)
    ax.grid(color="#E4E4E4",linewidth=.65)
    ax.minorticks_on()
    ax.grid(which="minor",color="#F2F2F2",linewidth=.45)
    for spine in ax.spines.values():
        spine.set_color("#7B7B7B")
    shape_legend=ax.legend(handles=[Line2D([0],[0],marker=SHAPES[c],color="#292929",
                             linestyle="None",markersize=8,label=c) for c in CATEGORY],
                           title="Category",loc="center left",bbox_to_anchor=(1.02,.67),
                           frameon=False,fontsize=10,title_fontsize=11)
    shape_legend.get_title().set_fontweight("bold")
    ax.add_artist(shape_legend)
    group_legend=ax.legend(handles=[Line2D([0],[0],marker="o",color=COLORS[g],
                             linestyle="None",markersize=8,label=g) for g in GROUPS],
                           title="Group",loc="center left",bbox_to_anchor=(1.02,.31),
                           frameon=False,fontsize=10,title_fontsize=11)
    group_legend.get_title().set_fontweight("bold")
    fig.text(.115,.025,"Ellipses describe synthetic point dispersion; they are not confidence regions.",
             fontsize=9,color="#596773")
    fig.savefig(BASE/"synthetic_pca.png",dpi=180)
    plt.close(fig)
    print(f"Synthetic PCA complete: {counts.shape[0]} artificial samples; {counts.shape[1]} features.")

if __name__ == "__main__":
    main()
