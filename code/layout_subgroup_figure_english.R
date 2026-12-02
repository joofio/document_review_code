# Presentation-only adaptation of layout_subgroup_figure.R.
# Data source: corrected_figures_and_sensitivity.ipynb, cell 37 export.
# Original hospital subgroup keys and every numerical summary are unchanged.
d <- read.csv('paper/corrected_figures_results/table_subgroup_halflife.csv', check.names=FALSE)
cat_stats <- read.csv('paper/harmonized_results/category_halflife.csv', check.names=FALSE)
labels <- unlist(jsonlite::fromJSON('paper/revision_assets/subgroup_labels_en.json'))
stopifnot(!anyDuplicated(names(labels)), all(d$GRUPO %in% names(labels)))
png('paper/revision_assets/subgroup_halflife_english.png', width=6.5, height=7.8, units='in', res=300, pointsize=8)
layout(matrix(1:3, ncol=1), heights=c(1.05,5.3,1.45))
for (category in c('Laboratory Tests','Imaging','Cardiology')) {
  s <- d[d[['Clinical Category']]==category & d$n_docs>=30, ]
  s <- s[order(s$median_t50), ]
  n <- nrow(s)
  par(mai=c(.23,3.05,.24,.12), mgp=c(1.35,.35,0), tcl=-.15, family='sans')
  xmax <- max(s$p75_t90,s$p75_t50)*1.04
  plot(NA, xlim=c(0,xmax), ylim=c(.4,n+.6), xlab='Days', ylab='', yaxt='n', bty='n', cex.lab=.95, cex.axis=.9)
  abline(v=axTicks(1),col='#e5e7eb',lwd=.6)
  for (j in seq_len(n)) {
    y <- n-j+1
    rect(0,y-.29,s$median_t50[j],y-.02,col='#3676b6',border=NA)
    rect(0,y+.02,s$median_t90[j],y+.29,col='#e6a344',border=NA)
    segments(s$p25_t50[j],y-.15,s$p75_t50[j],y-.15,col='#3676b6',lwd=.9)
    segments(s$p25_t90[j],y+.15,s$p75_t90[j],y+.15,col='#e6a344',lwd=.9)
  }
  axis(2, at=n:1, labels=unname(labels[s$GRUPO]), las=1, tick=FALSE, cex.axis=.90)
  med <- cat_stats$median_t50_days[cat_stats[['Clinical Category']]==category]
  abline(v=med,lty=3,col='#414141')
  title(main=category, adj=0, line=.6, cex.main=1.15)
  if(category=='Laboratory Tests') legend(x=-35,y=1.55,c('Median t50','Median t90','Category median t50'),fill=c('#3676b6','#e6a344',NA),border=NA,lty=c(NA,NA,3),col=c(NA,NA,'#414141'),bty='n',cex=.95,xpd=NA)
}
dev.off()
