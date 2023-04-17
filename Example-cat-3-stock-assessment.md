
See also: [Getting set up](Getting-set-up), [Running a TAF
analysis](Running-a-TAF-analysis), [Creating TAF
datasets](Creating-TAF-datasets).

This page was based on using the `icesTAF` package version `4.2.0` dated
`2023-03-21`.

The resulting TAF analysis created from this example is on GitHub:
[github.com/ices-taf-dev/ices_cat_3_template](https://github.com/ices-taf-dev/ices_cat_3_template),
if you dont want to build up the code yourself by following the example,
you can skip to the end and run on your computer by downloading the
complete code and running it like this:

``` r
# get code
run_dir <- download.analysis("ices-taf-dev/ices_cat_3_template")
# view downloaded code
browseURL(run_dir)

# run analysis
run.analysis(run_dir)
# view result
browseURL(run_dir)
```

The final project should look like this:

    ## Warning: package 'cat3advice' is not available for this version of R
    ## 
    ## A version of this package for your version of R might be available elsewhere,
    ## see the ideas at
    ## https://cran.r-project.org/doc/manuals/r-patched/R-admin.html#Installing-packages

    ## Warning in tar(targz, pkg, compression = "gzip"): storing paths of more than 100 bytes is not portable:
    ##   'shfischer-cat3advice-ad220eb/vignettes/cat3advice_files/figure-markdown_strict/unnamed-chunk-11-1.png'

    ## Warning in tar(targz, pkg, compression = "gzip"): storing paths of more than 100 bytes is not portable:
    ##   'shfischer-cat3advice-ad220eb/vignettes/cat3advice_files/figure-markdown_strict/unnamed-chunk-12-1.png'

    ## Warning in tar(targz, pkg, compression = "gzip"): storing paths of more than 100 bytes is not portable:
    ##   'shfischer-cat3advice-ad220eb/vignettes/cat3advice_files/figure-markdown_strict/unnamed-chunk-13-1.png'

    ## Warning in tar(targz, pkg, compression = "gzip"): storing paths of more than 100 bytes is not portable:
    ##   'shfischer-cat3advice-ad220eb/vignettes/cat3advice_files/figure-markdown_strict/unnamed-chunk-14-1.png'

    ## Warning in tar(targz, pkg, compression = "gzip"): storing paths of more than 100 bytes is not portable:
    ##   'shfischer-cat3advice-ad220eb/vignettes/cat3advice_files/figure-markdown_strict/unnamed-chunk-15-1.png'

    ## Warning in tar(targz, pkg, compression = "gzip"): storing paths of more than 100 bytes is not portable:
    ##   'shfischer-cat3advice-ad220eb/vignettes/cat3advice_files/figure-markdown_strict/unnamed-chunk-16-1.png'

    ## Warning in tar(targz, pkg, compression = "gzip"): storing paths of more than 100 bytes is not portable:
    ##   'shfischer-cat3advice-ad220eb/vignettes/cat3advice_files/figure-markdown_strict/unnamed-chunk-17-1.png'

    ## Warning in tar(targz, pkg, compression = "gzip"): storing paths of more than 100 bytes is not portable:
    ##   'shfischer-cat3advice-ad220eb/vignettes/cat3advice_files/figure-markdown_strict/unnamed-chunk-23-1.png'

    ## Warning in tar(targz, pkg, compression = "gzip"): storing paths of more than 100 bytes is not portable:
    ##   'shfischer-cat3advice-ad220eb/vignettes/cat3advice_files/figure-markdown_strict/unnamed-chunk-24-1.png'

    ## Warning in tar(targz, pkg, compression = "gzip"): storing paths of more than 100 bytes is not portable:
    ##   'shfischer-cat3advice-ad220eb/vignettes/cat3advice_files/figure-markdown_strict/unnamed-chunk-24-2.png'

    ## Warning in tar(targz, pkg, compression = "gzip"): storing paths of more than 100 bytes is not portable:
    ##   'shfischer-cat3advice-ad220eb/vignettes/cat3advice_files/figure-markdown_strict/unnamed-chunk-25-1.png'

    ## Warning in tar(targz, pkg, compression = "gzip"): storing paths of more than 100 bytes is not portable:
    ##   'shfischer-cat3advice-ad220eb/vignettes/cat3advice_files/figure-markdown_strict/unnamed-chunk-25-2.png'

    ## Warning in tar(targz, pkg, compression = "gzip"): storing paths of more than 100 bytes is not portable:
    ##   'shfischer-cat3advice-ad220eb/vignettes/cat3advice_files/figure-markdown_strict/unnamed-chunk-33-1.png'

    ## Warning in tar(targz, pkg, compression = "gzip"): storing paths of more than 100 bytes is not portable:
    ##   'shfischer-cat3advice-ad220eb/vignettes/cat3advice_files/figure-markdown_strict/unnamed-chunk-34-1.png'

    ## Warning in tar(targz, pkg, compression = "gzip"): storing paths of more than 100 bytes is not portable:
    ##   'shfischer-cat3advice-ad220eb/vignettes/cat3advice_files/figure-markdown_strict/unnamed-chunk-37-1.png'

    ## Warning in tar(targz, pkg, compression = "gzip"): storing paths of more than 100 bytes is not portable:
    ##   'shfischer-cat3advice-ad220eb/vignettes/cat3advice_files/figure-markdown_strict/unnamed-chunk-38-1.png'

    ## Warning in tar(targz, pkg, compression = "gzip"): storing paths of more than 100 bytes is not portable:
    ##   'shfischer-cat3advice-ad220eb/vignettes/cat3advice_files/figure-markdown_strict/unnamed-chunk-39-1.png'

    ## Warning in tar(targz, pkg, compression = "gzip"): storing paths of more than 100 bytes is not portable:
    ##   'shfischer-cat3advice-ad220eb/vignettes/cat3advice_files/figure-markdown_strict/unnamed-chunk-40-1.png'

    ## Warning in tar(targz, pkg, compression = "gzip"): storing paths of more than 100 bytes is not portable:
    ##   'shfischer-cat3advice-ad220eb/vignettes/cat3advice_files/figure-markdown_strict/unnamed-chunk-41-1.png'

    ## Warning in tar(targz, pkg, compression = "gzip"): storing paths of more than 100 bytes is not portable:
    ##   'shfischer-cat3advice-ad220eb/vignettes/cat3advice_files/figure-markdown_strict/unnamed-chunk-43-1.png'

    ## Warning in tar(targz, pkg, compression = "gzip"): storing paths of more than 100 bytes is not portable:
    ##   'shfischer-cat3advice-ad220eb/vignettes/cat3advice_files/figure-markdown_strict/unnamed-chunk-45-1.png'

    ## Warning in tar(targz, pkg, compression = "gzip"): storing paths of more than 100 bytes is not portable:
    ##   'shfischer-cat3advice-ad220eb/vignettes/cat3advice_files/figure-markdown_strict/unnamed-chunk-46-1.png'

    ## Warning in install.packages(tgz, lib = lib, repos = NULL, quiet = quiet): installation of package
    ## 'software/cat3advice_ad220eb.tar.gz' had non-zero exit status

    ## Error in taf.library(cat3advice) : directory 'boot/library' not found
    ## Error in library(cat3advice) : there is no package called 'cat3advice'

``` r
                                      
 cat-3-example                        
  ¦--bootstrap                        
  ¦   ¦--data                         
  ¦   ¦   ¦--advice_history.csv       
  ¦   ¦   ¦--FSP7e.csv                
  ¦   ¦   °--InterCatch_length.csv    
  ¦   ¦--DATA.bib                     
  ¦   ¦--initial                      
  ¦   ¦   °--data                     
  ¦   ¦       ¦--advice_history.csv   
  ¦   ¦       ¦--FSP7e.csv            
  ¦   ¦       °--InterCatch_length.csv
  ¦   ¦--software                     
  ¦   ¦   °--cat3advice_ad220eb.tar.gz
  ¦   °--SOFTWARE.bib                 
  ¦--data                             
  ¦   ¦--advice_history.csv           
  ¦   ¦--advice_history.rds           
  ¦   ¦--idx.csv                      
  ¦   ¦--idx.rds                      
  ¦   ¦--length_data.csv              
  ¦   °--length_data.rds              
  ¦--data.R                           
  ¦--model.R                          
  ¦--README.Rmd                       
  °--report.R                         
```
