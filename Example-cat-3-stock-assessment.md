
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

``` r
                                                      
 cat-3-example                                        
  ¦--boot                                             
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
  ¦   ¦--library                                      
  ¦   ¦   ¦--cat3advice                               
  ¦   ¦   ¦   ¦--data                                 
  ¦   ¦   ¦   ¦   ¦--Rdata.rdb                        
  ¦   ¦   ¦   ¦   ¦--Rdata.rds                        
  ¦   ¦   ¦   ¦   °--Rdata.rdx                        
  ¦   ¦   ¦   ¦--DESCRIPTION                          
  ¦   ¦   ¦   ¦--help                                 
  ¦   ¦   ¦   ¦   ¦--aliases.rds                      
  ¦   ¦   ¦   ¦   ¦--AnIndex                          
  ¦   ¦   ¦   ¦   ¦--cat3advice.rdb                   
  ¦   ¦   ¦   ¦   ¦--cat3advice.rdx                   
  ¦   ¦   ¦   ¦   °--paths.rds                        
  ¦   ¦   ¦   ¦--html                                 
  ¦   ¦   ¦   ¦   ¦--00Index.html                     
  ¦   ¦   ¦   ¦   °--R.css                            
  ¦   ¦   ¦   ¦--INDEX                                
  ¦   ¦   ¦   ¦--Meta                                 
  ¦   ¦   ¦   ¦   ¦--data.rds                         
  ¦   ¦   ¦   ¦   ¦--features.rds                     
  ¦   ¦   ¦   ¦   ¦--hsearch.rds                      
  ¦   ¦   ¦   ¦   ¦--links.rds                        
  ¦   ¦   ¦   ¦   ¦--nsInfo.rds                       
  ¦   ¦   ¦   ¦   ¦--package.rds                      
  ¦   ¦   ¦   ¦   °--Rd.rds                           
  ¦   ¦   ¦   ¦--NAMESPACE                            
  ¦   ¦   ¦   °--R                                    
  ¦   ¦   ¦       ¦--cat3advice                       
  ¦   ¦   ¦       ¦--cat3advice.rdb                   
  ¦   ¦   ¦       °--cat3advice.rdx                   
  ¦   ¦   ¦--icesAdvice                               
  ¦   ¦   ¦   ¦--data                                 
  ¦   ¦   ¦   ¦   ¦--Rdata.rdb                        
  ¦   ¦   ¦   ¦   ¦--Rdata.rds                        
  ¦   ¦   ¦   ¦   °--Rdata.rdx                        
  ¦   ¦   ¦   ¦--DESCRIPTION                          
  ¦   ¦   ¦   ¦--help                                 
  ¦   ¦   ¦   ¦   ¦--aliases.rds                      
  ¦   ¦   ¦   ¦   ¦--AnIndex                          
  ¦   ¦   ¦   ¦   ¦--icesAdvice.rdb                   
  ¦   ¦   ¦   ¦   ¦--icesAdvice.rdx                   
  ¦   ¦   ¦   ¦   °--paths.rds                        
  ¦   ¦   ¦   ¦--html                                 
  ¦   ¦   ¦   ¦   ¦--00Index.html                     
  ¦   ¦   ¦   ¦   °--R.css                            
  ¦   ¦   ¦   ¦--INDEX                                
  ¦   ¦   ¦   ¦--Meta                                 
  ¦   ¦   ¦   ¦   ¦--data.rds                         
  ¦   ¦   ¦   ¦   ¦--features.rds                     
  ¦   ¦   ¦   ¦   ¦--hsearch.rds                      
  ¦   ¦   ¦   ¦   ¦--links.rds                        
  ¦   ¦   ¦   ¦   ¦--nsInfo.rds                       
  ¦   ¦   ¦   ¦   ¦--package.rds                      
  ¦   ¦   ¦   ¦   °--Rd.rds                           
  ¦   ¦   ¦   ¦--NAMESPACE                            
  ¦   ¦   ¦   ¦--NEWS.md                              
  ¦   ¦   ¦   °--R                                    
  ¦   ¦   ¦       ¦--icesAdvice                       
  ¦   ¦   ¦       ¦--icesAdvice.rdb                   
  ¦   ¦   ¦       °--icesAdvice.rdx                   
  ¦   ¦   °--patchwork                                
  ¦   ¦       ¦--DESCRIPTION                          
  ¦   ¦       ¦--doc                                  
  ¦   ¦       ¦   ¦--index.html                       
  ¦   ¦       ¦   ¦--patchwork.html                   
  ¦   ¦       ¦   ¦--patchwork.R                      
  ¦   ¦       ¦   °--patchwork.Rmd                    
  ¦   ¦       ¦--help                                 
  ¦   ¦       ¦   ¦--aliases.rds                      
  ¦   ¦       ¦   ¦--AnIndex                          
  ¦   ¦       ¦   ¦--figures                          
  ¦   ¦       ¦   ¦   ¦--logo.png                     
  ¦   ¦       ¦   ¦   ¦--logo.svg                     
  ¦   ¦       ¦   ¦   ¦--README-example-1.png         
  ¦   ¦       ¦   ¦   ¦--README-unnamed-chunk-10-1.png
  ¦   ¦       ¦   ¦   ¦--README-unnamed-chunk-11-1.png
  ¦   ¦       ¦   ¦   ¦--README-unnamed-chunk-2-1.png 
  ¦   ¦       ¦   ¦   ¦--README-unnamed-chunk-3-1.png 
  ¦   ¦       ¦   ¦   ¦--README-unnamed-chunk-4-1.png 
  ¦   ¦       ¦   ¦   ¦--README-unnamed-chunk-5-1.png 
  ¦   ¦       ¦   ¦   ¦--README-unnamed-chunk-6-1.png 
  ¦   ¦       ¦   ¦   ¦--README-unnamed-chunk-7-1.png 
  ¦   ¦       ¦   ¦   ¦--README-unnamed-chunk-8-1.png 
  ¦   ¦       ¦   ¦   °--README-unnamed-chunk-9-1.png 
  ¦   ¦       ¦   ¦--patchwork.rdb                    
  ¦   ¦       ¦   ¦--patchwork.rdx                    
  ¦   ¦       ¦   °--paths.rds                        
  ¦   ¦       ¦--html                                 
  ¦   ¦       ¦   ¦--00Index.html                     
  ¦   ¦       ¦   °--R.css                            
  ¦   ¦       ¦--INDEX                                
  ¦   ¦       ¦--LICENSE                              
  ¦   ¦       ¦--Meta                                 
  ¦   ¦       ¦   ¦--features.rds                     
  ¦   ¦       ¦   ¦--hsearch.rds                      
  ¦   ¦       ¦   ¦--links.rds                        
  ¦   ¦       ¦   ¦--nsInfo.rds                       
  ¦   ¦       ¦   ¦--package.rds                      
  ¦   ¦       ¦   ¦--Rd.rds                           
  ¦   ¦       ¦   °--vignette.rds                     
  ¦   ¦       ¦--NAMESPACE                            
  ¦   ¦       ¦--NEWS.md                              
  ¦   ¦       °--R                                    
  ¦   ¦           ¦--patchwork                        
  ¦   ¦           ¦--patchwork.rdb                    
  ¦   ¦           °--patchwork.rdx                    
  ¦   ¦--software                                     
  ¦   ¦   ¦--cat3advice_ad220eb.tar.gz                
  ¦   ¦   ¦--icesAdvice_45e5fdb.tar.gz                
  ¦   ¦   °--patchwork_7cb42c9.tar.gz                 
  ¦   °--SOFTWARE.bib                                 
  ¦--data                                             
  ¦   ¦--advice_history.csv                           
  ¦   ¦--advice_history.rds                           
  ¦   ¦--idx.csv                                      
  ¦   ¦--idx.rds                                      
  ¦   ¦--length_data.csv                              
  ¦   °--length_data.rds                              
  ¦--data.R                                           
  ¦--model                                            
  ¦   °--advice.rds                                   
  ¦--model.R                                          
  ¦--README.Rmd                                       
  ¦--report                                           
  ¦   ¦--figures                                      
  ¦   ¦   ¦--rfb_b.png                                
  ¦   ¦   ¦--rfb_f.png                                
  ¦   ¦   ¦--rfb_Lc.png                               
  ¦   ¦   ¦--rfb_Lmean.png                            
  ¦   ¦   ¦--rfb_r.png                                
  ¦   ¦   °--rfb_rb.png                               
  ¦   °--tables                                       
  ¦       °--advice_table.txt                         
  ¦--report.R                                         
  °--report_sg.R                                      
```

And the figures that were produced are:

![](img/rfb_b.png)

![](img/rfb_f.png)

![](img/rfb_Lc.png)

![](img/rfb_Lmean.png)

![](img/rfb_r.png)

![](img/rfb_rb.png)
