
See also: [Getting set up](Getting-set-up), [Running a TAF
analysis](Running-a-TAF-analysis), [Creating TAF
datasets](Creating-TAF-datasets).

This page was based on using the `icesTAF` package version `4.2.0` dated
`2023-03-21`.

The resulting TAF analysis created from this example is on GitHub:
[github.com/ices-taf-dev/ices_cat_5_template](https://github.com/ices-taf-dev/ices_cat_5_template),
if you dont want to build up the code yourself by following the example,
you can skip to the end and run on your computer by downloading the
complete code and running it like this:

``` r
# get code
run_dir <- download.analysis("ices-taf-dev/ices_cat_5_template")
# view downloaded code
browseURL(run_dir)

# run analysis
run.analysis(run_dir)
# view result
browseURL(run_dir)
```

The final project should look like this:

    ## Error in stockInfo(StockCode = "san.sa.6", AssessmentYear = 2019, ContactPerson = "sarahlmillar@ices.dk",  : 
    ##   argument "StockCategory" is missing, with no default

``` r
                                                 
 cat-5-example                                   
  ¦--bootstrap                                   
  ¦   ¦--data                                    
  ¦   ¦   ¦--reportTemplate.docx                 
  ¦   ¦   °--sandeel_assessment_1982_2018.csv    
  ¦   ¦--DATA.bib                                
  ¦   °--initial                                 
  ¦       °--data                                
  ¦           °--sandeel_assessment_1982_2018.csv
  ¦--data                                        
  ¦   °--summary_catch.csv                       
  ¦--data.R                                      
  ¦--output                                      
  ¦--output.R                                    
  ¦--report                                      
  ¦   ¦--catches_by_halfyear_bar.png             
  ¦   ¦--catches_by_halfyear_stack.png           
  ¦   ¦--report.docx                             
  ¦   ¦--summary_catch.csv                       
  ¦   ¦--summary_catch.html                      
  ¦   °--summary_catch.png                       
  ¦--report.R                                    
  ¦--report.Rmd                                  
  ¦--report_doc.R                                
  ¦--report_plots.R                              
  ¦--report_tables.R                             
  °--utilities.R                                 
```

And the figures that were produced are:

![](img/catches_by_halfyear_bar.png)

![](img/catches_by_halfyear_stack.png)

![](img/summary_catch.png)
