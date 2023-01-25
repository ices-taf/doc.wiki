
See also: [Getting set up](Getting-set-up), [Running a TAF
analysis](Running-a-TAF-analysis), [Creating TAF
datasets](Creating-TAF-datasets).

This page was based on using the `icesTAF` package version `4.1.0` dated
`2023-01-23`.

This example requires a package to be installed that is not on CRAN.
Please ensure you have the package `stockasessment` by running

``` r
# Download and install stockassessment in R
install.packages("stockassessment", repos = "https://fishfollower.r-universe.dev")
```

The resulting TAF analysis created from this example is on GitHub:
[github.com/ices-taf-dev/wiki-example-stockassessment](https://github.com/ices-taf-dev/wiki-example-stockassessment),
if you dont want to build up the code yourself by following the example,
you can skip to the end and run on your computer by downloading the
complete code and running it like this:

``` r
# get code
run_dir <- download.analysis("ices-taf-dev/wiki-example-stockassessment")
# view downloaded code
browseURL(run_dir)

# run analysis
run.analysis(run_dir)
# view result
browseURL(run_dir)
```

## In this guide

  - [Creating an empty stockassessment.org TAF
    project](#creating-an-empty-stockassessment.org-TAF-project)
  - [Preprocess the data](#preprocess-the-data)
  - [Running a model](#running-a-model)
  - [Writing TAF tables](#writing-taf-tables)
  - [Formatted output for reporting](#formatted-output-for-reporting)

## Creating an empty stockassessment.org TAF project

First we create an empty TAF project set up with a bootstrap section for
a stock assessment created on stock
[stockassessment.org/](https://stockassessment.org/), and in this case
we will call it `example-4` and choose the run called:
`WBCod_2021_cand01`, and then moving our working directory to this
folder. We do this by running

``` r
taf.skeleton.sa.org("example-4", "Cod_27_5b1")
```

    ## To run this template please ensure you have the package:
    ##  stockasessment
    ## by running:
    ##  install.packages("stockassessment", repos = "https://fishfollower.r-universe.dev")

``` r
setwd("example-4")
```

resulting in the following:

``` r
                     
 example-4           
  ¦--bootstrap       
  ¦   ¦--DATA.bib    
  ¦   ¦--initial     
  ¦   ¦   °--data    
  ¦   ¦--sam_config.R
  ¦   °--sam_data.R  
  ¦--data.R          
  ¦--model.R         
  ¦--output.R        
  °--report.R        
```

    ## repo: ices-taf-dev/wiki-example-stockassessment has been downloaded to: C:\Users\colin\AppData\Local\Temp\RtmpcHh2fL

and after running

``` r
setwd(tafdir)
taf.bootstrap()
```

    ## [12:48:34] Boot procedure running...

    ## Processing DATA.bib

    ## [12:48:34] * sam_data

    ## [12:48:35] * sam_config

    ## [12:48:35] Boot procedure done

your project should now look like this:

``` r
                           
 example-4                 
  ¦--bootstrap             
  ¦   ¦--data              
  ¦   ¦   ¦--sam_config    
  ¦   ¦   ¦   °--model.cfg 
  ¦   ¦   °--sam_data      
  ¦   ¦       ¦--cn.dat    
  ¦   ¦       ¦--cw.dat    
  ¦   ¦       ¦--dw.dat    
  ¦   ¦       ¦--lf.dat    
  ¦   ¦       ¦--lw.dat    
  ¦   ¦       ¦--mo.dat    
  ¦   ¦       ¦--nm.dat    
  ¦   ¦       ¦--pf.dat    
  ¦   ¦       ¦--pm.dat    
  ¦   ¦       ¦--survey.dat
  ¦   ¦       °--sw.dat    
  ¦   ¦--DATA.bib          
  ¦   ¦--initial           
  ¦   ¦   °--data          
  ¦   ¦--sam_config.R      
  ¦   °--sam_data.R        
  ¦--data.R                
  ¦--model.R               
  ¦--output.R              
  °--report.R              
```

Now we have a input data and the fitted model object that we can use to
create some standard TAF files.

## Preprocess the data

Now that you have created the file structure and uploaded your data,
it’s time to turn your attention to the `data.R` script. The purpose
of this script is to do some data processing. This could be (among other
things):

  - calculating a plus group,
  - taking averages of survey indices,
  - calculating fill-in values and removing outliers,
  - calculating smoothed time series

The `data.R` script should also write out input data into flat `.csv`
files, so they are readable and reviewable by others.

In this section we will build the script up in sections. First we need
to load the libraries and get the data required for the script. It is
good practice to write your analysis in several scripts with each script
being as independent as possible. This will allow you to return to your
analysis and work on a specific section, and not worry too much about
whether you have loaded the correct libraries and data. So the first
step is always to load libraries, then load the data required.

It is also considered good practice to create (or ensure) that the
output directory for the TAF section you are working in exists. Hence
the start of your script will be structured like this:

``` r
## Preprocess data, write TAF data tables

## Before:
## After:

## load libraries
library(icesTAF)
library(stockassessment)

# ensure directory
mkdir("data")

#  Read underlying data from bootstrap/data
# ...
```

For the example we are working with here this becomes

``` r
## Preprocess data, write TAF data tables

## Before:
## After:

## load libraries
library(icesTAF)
library(stockassessment)

# ensure directory
mkdir("data")

#  Read underlying data from bootstrap/data
# quick utility function
read.ices.taf <- function(...) {
  read.ices(taf.data.path("sam_data", ...))
}

#  ## Catch-numbers-at-age ##
catage <- read.ices.taf("cn.dat")

#  ## Catch-weight-at-age ##
wcatch <- read.ices.taf("cw.dat")
wdiscards <- read.ices.taf("dw.dat")
wlandings <- read.ices.taf("lw.dat")

#  ## Natural-mortality ##
natmort <- read.ices.taf("nm.dat")

# maturity
maturity <- read.ices.taf("mo.dat")

#  ## Proportion of F before spawning ##
propf <- read.ices.taf("pf.dat")

#  ## Proportion of M before spawning ##
propm <- read.ices.taf("pm.dat")

#  ## Stock-weight-at-age ##
wstock <- read.ices.taf("sw.dat")

# Landing fraction in catch at age
landfrac <- read.ices.taf("lf.dat")

# survey data
surveys <- read.ices.taf("survey.dat")
```

The next step is to do any preprocessing or calculations that you may
need to do. In this simple example we don’t need to do much

``` r
## 2 Preprocess data

# landings
latage <- catage * landfrac
datage <- catage * (1 - landfrac)

# put surveys in seperate matrices (for writing out)
survey_summer <- surveys[[1]]
survey_spring <- surveys[[2]]
```

And finally when we are done, it is recommended that you write out your
input data in a human (easily) readable form. CSV is always a good
option as it is easily read into R and Excel etc.

``` r
## 3 Write TAF tables to data directory
write.taf(
  c(
    "catage", "latage", "datage", "wstock", "wcatch",
    "wdiscards", "wlandings", "natmort", "propf", "propm",
    "landfrac", "survey_summer", "survey_spring"
  ),
  dir = "data"
)

## write model files

dat <- setup.sam.data(
  surveys = surveys,
  residual.fleet = catage,
  prop.mature = maturity,
  stock.mean.weight = wstock,
  catch.mean.weight = wcatch,
  dis.mean.weight = wdiscards,
  land.mean.weight = wlandings,
  prop.f = propf,
  prop.m = propm,
  natural.mortality = natmort,
  land.frac = landfrac
)

save(dat, file = "data/data.RData")
```

And this concludes the data script. To test the script you can run
`sourceTAF("data")`

``` r
sourceTAF("data")
```

    ## [12:48:35] data.R running...

    ## [12:48:35]   data.R done

your project should now look like this:

``` r
                           
 example-4                 
  ¦--bootstrap             
  ¦   ¦--data              
  ¦   ¦   ¦--sam_config    
  ¦   ¦   ¦   °--model.cfg 
  ¦   ¦   °--sam_data      
  ¦   ¦       ¦--cn.dat    
  ¦   ¦       ¦--cw.dat    
  ¦   ¦       ¦--dw.dat    
  ¦   ¦       ¦--lf.dat    
  ¦   ¦       ¦--lw.dat    
  ¦   ¦       ¦--mo.dat    
  ¦   ¦       ¦--nm.dat    
  ¦   ¦       ¦--pf.dat    
  ¦   ¦       ¦--pm.dat    
  ¦   ¦       ¦--survey.dat
  ¦   ¦       °--sw.dat    
  ¦   ¦--DATA.bib          
  ¦   ¦--initial           
  ¦   ¦   °--data          
  ¦   ¦--sam_config.R      
  ¦   °--sam_data.R        
  ¦--data                  
  ¦   ¦--catage.csv        
  ¦   ¦--data.RData        
  ¦   ¦--datage.csv        
  ¦   ¦--landfrac.csv      
  ¦   ¦--latage.csv        
  ¦   ¦--maturity.csv      
  ¦   ¦--natmort.csv       
  ¦   ¦--propf.csv         
  ¦   ¦--propm.csv         
  ¦   ¦--wcatch.csv        
  ¦   ¦--wdiscards.csv     
  ¦   ¦--wlandings.csv     
  ¦   °--wstock.csv        
  ¦--data.R                
  ¦--model.R               
  ¦--output.R              
  °--report.R              
```

## Running a model

Although in this example the model has already been run elsewhere, we
can still choose to rerun the model or even conduct further analyses.
Here we load the model from the `bootstrap/data` folder and run a
retrospective analysis. then save the results in the model folder.

``` r
## Run analysis, write model results

## Before:
## After:

# load libraries
library(icesTAF)
library(stockassessment)

# ensure model dir exists
mkdir("model")

# load data required
load("data/data.RData", verbose = TRUE)

# setup configuration
conf <-
  loadConf(
    dat,
    "bootstrap/data/sam_config/model.cfg",
    patch = TRUE
  )

# define parameters
par <- defpar(dat, conf)

# fit model
fit <- sam.fit(dat, conf, par)

# retrospective fits
retro_fit <- retro(fit, year = 5)

# save model fits
save(fit, file = "model/fit.RData")
save(retro_fit, file = "model/retro_fit.RData")
```

And this concludes the model script. To test the script you can run
`sourceTAF("model")`

``` r
sourceTAF("model")
```

    ## [12:48:35] model.R running...

    ## Loading objects:
    ##   dat
    ## iter: 1  value: 1860.338 mgc: 47.84058 ustep: 1 
    ## iter: 2  value: 1724.419 mgc: 6.3887 ustep: 0.4367355 
    ## iter: 3  value: 1686.559 mgc: 3.653541 ustep: 0.6608936 
    ## iter: 4  value: 1673.525 mgc: 0.4763605 ustep: 0.8129723 
    ## iter: 5  value: 1670.067 mgc: 0.1618514 ustep: 0.9016596 
    ## iter: 6  value: 1669.472 mgc: 0.05912983 ustep: 0.9495626 
    ## iter: 7  value: 1669.358 mgc: 0.04497455 ustep: 0.9744576 
    ## iter: 8  value: 1669.313 mgc: 0.05775882 ustep: 0.9871475 
    ## iter: 9  value: 1669.293 mgc: 0.06042073 ustep: 0.9935536 
    ## iter: 10  value: 1669.289 mgc: 0.04412521 ustep: 0.9967719 
    ## iter: 11  value: 1669.289 mgc: 0.01164857 ustep: 0.9983848 
    ## iter: 12  value: 1669.289 mgc: 0.001181667 ustep: 0.9991922 
    ## iter: 13  value: 1669.289 mgc: 1.114121e-05 ustep: 0.999596 
    ## iter: 14  value: 1669.289 mgc: 6.228625e-08 ustep: 0.999798 
    ## iter: 15  mgc: 4.433781e-10 
    ## iter: 1  mgc: 4.433781e-10 
    ## Matching hessian patterns... Done
    ## outer mgc:  390.7292 
    ##   0:     1747.6449: -5.00000 -5.00000 -5.00000 -5.00000 -5.00000 -5.00000 -5.00000 -5.00000 -5.00000 -5.00000 -5.00000 -5.00000 -5.00000 -5.00000 -5.00000 -5.00000 -0.700000 -0.700000 -0.350000 -0.350000 -0.350000 -0.350000 -0.350000 -0.350000 -0.350000 -0.350000 0.0500000 0.500000
    ## iter: 1  value: 1388.766 mgc: 4.958791 ustep: 0.8994163 
    ## iter: 2  value: 1388.417 mgc: 1.255815 ustep: 0.9483808 
    ## iter: 3  value: 1388.41 mgc: 0.05099342 ustep: 0.973851 
    ## iter: 4  value: 1388.408 mgc: 0.003412582 ustep: 0.9868402 
    ## iter: 5  value: 1388.407 mgc: 0.001921743 ustep: 0.993399 
    ## iter: 6  value: 1388.407 mgc: 0.0006953708 ustep: 0.9966944 
    ## iter: 7  value: 1388.407 mgc: 0.0001172822 ustep: 0.998346 
    ## iter: 8  value: 1388.407 mgc: 8.452221e-06 ustep: 0.9991727 
    ## iter: 9  value: 1388.407 mgc: 3.386524e-07 ustep: 0.9995863 
    ## iter: 10  value: 1388.407 mgc: 1.043245e-08 ustep: 0.9997932 
    ## iter: 11  mgc: 1.573977e-10 
    ## iter: 1  mgc: 1.573977e-10 
    ## outer mgc:  122.129 
    ##   1:     1488.3900: -4.96176 -4.99876 -4.99956 -5.01369 -5.01761 -5.01877 -5.01358 -5.00712 -5.24352 -5.07760 -5.02121 -4.99011 -4.99065 -4.99881 -5.01171 -5.05203 -0.892357 -0.727820 -0.329154 0.0731462 -0.548758 -0.281649 -0.520372 0.440235 -0.440909 -0.355986 0.0122816 0.563143
    ## iter: 1  value: 823.7689 mgc: 10.77783 ustep: 1 
    ## iter: 2  value: 823.2796 mgc: 1.332756 ustep: 1 
    ## iter: 3  value: 823.2732 mgc: 0.07675421 ustep: 1 
    ## iter: 4  value: 823.2732 mgc: 0.003738069 ustep: 1 
    ## iter: 5  value: 823.2732 mgc: 7.861681e-05 ustep: 1 
    ## iter: 6  mgc: 2.405173e-09 
    ## iter: 1  mgc: 2.405173e-09 
    ## outer mgc:  74.94352 
    ##   2:     1344.0543: -5.00806 -4.94721 -4.99873 -5.04735 -5.06224 -5.06375 -5.03660 -5.00954 -5.36930 -5.31638 -5.10585 -4.98223 -4.96950 -4.99091 -5.03165 -5.16397 -1.22735 -0.780227 -0.324479 -0.478833 -1.01724 -0.227123 -0.784262 0.833682 -0.520383 -0.382140 -0.0567795 0.696132
    ## iter: 1  value: 607.9601 mgc: 11.35022 ustep: 1 
    ## iter: 2  value: 607.8626 mgc: 0.6456235 ustep: 1 
    ## iter: 3  value: 607.8625 mgc: 0.01402659 ustep: 1 
    ## iter: 4  value: 607.8625 mgc: 5.041685e-05 ustep: 1 
    ## iter: 5  mgc: 1.097645e-09 
    ## iter: 1  mgc: 1.097645e-09 
    ## outer mgc:  181.7056 
    ##   3:     1277.0042: -5.22891 -5.04565 -4.99259 -5.08271 -5.12940 -5.14843 -5.09476 -5.08337 -5.45853 -5.71752 -5.27269 -5.01211 -4.97054 -5.00425 -5.07699 -5.29519 -1.55916 -0.835792 -0.325407 -0.0811275 -1.26930 0.0692157 -0.773488  1.14702 -0.173165 -0.394850 -0.202005 0.895772
    ## iter: 1  value: 150.8322 mgc: 25.04224 ustep: 1 
    ## iter: 2  value: 144.0694 mgc: 5.621321 ustep: 1 
    ## iter: 3  value: 144.0192 mgc: 0.6302201 ustep: 1 
    ## iter: 4  value: 144.0192 mgc: 0.008348816 ustep: 1 
    ## iter: 5  value: 144.0192 mgc: 2.132115e-06 ustep: 1 
    ## iter: 6  mgc: 1.100231e-13 
    ## iter: 1  mgc: 1.100231e-13 
    ## outer mgc:  69.80942 
    ##   4:     1165.5623: -5.40351 -5.20849 -5.03265 -5.10861 -5.18449 -5.21992 -5.16081 -5.17680 -5.50612 -5.96386 -5.38538 -5.04467 -4.98086 -5.01902 -5.10609 -5.36648 -1.76581 -0.883148 -0.357566 -0.808526 -1.52218 0.263545 -0.694124  1.27332 -0.457036 -0.425283 -0.362404  1.06968
    ## iter: 1  value: 6.077954 mgc: 12.59678 ustep: 1 
    ## iter: 2  value: 5.384042 mgc: 1.033278 ustep: 1 
    ## iter: 3  value: 5.381587 mgc: 0.05312872 ustep: 1 
    ## iter: 4  value: 5.381586 mgc: 0.0001966 ustep: 1 
    ## iter: 5  value: 5.381586 mgc: 7.324266e-07 ustep: 1 
    ## iter: 6  mgc: 9.015011e-14 
    ## iter: 1  mgc: 9.015011e-14 
    ## outer mgc:  114.4677 
    ##   5:     1103.8335: -5.49982 -5.67578 -5.09156 -5.10197 -5.21031 -5.26941 -5.26370 -5.27388 -5.57668 -6.38620 -5.58676 -5.13932 -5.04729 -5.08626 -5.18183 -5.48737 -1.82090 -0.906987 -0.374155 -0.649281 -1.71769 0.383677 -0.224832  1.49362 -0.192686 -0.391128 -0.560891  1.21957
    ## iter: 1  value: -315.3897 mgc: 11.31637 ustep: 0.8994163 
    ## iter: 2  value: -316.2029 mgc: 0.8581441 ustep: 0.9483808 
    ## iter: 3  value: -316.3049 mgc: 0.1176218 ustep: 0.973851 
    ## iter: 4  value: -316.3226 mgc: 0.06245484 ustep: 0.9868402 
    ## iter: 5  value: -316.3237 mgc: 0.01287681 ustep: 0.993399 
    ## iter: 6  value: -316.3237 mgc: 0.0009842186 ustep: 0.9966944 
    ## iter: 7  value: -316.3237 mgc: 2.269893e-05 ustep: 0.998346 
    ## iter: 8  value: -316.3237 mgc: 4.52414e-07 ustep: 0.9991727 
    ## iter: 9  mgc: 9.238075e-09 
    ## iter: 1  mgc: 9.238075e-09 
    ## outer mgc:  111.5356 
    ##   6:     1026.6564: -5.67418 -5.89485 -5.20037 -5.08460 -5.19890 -5.29022 -5.32179 -5.33955 -5.62492 -6.79420 -5.77992 -5.24691 -5.13044 -5.16317 -5.25979 -5.57630 -1.78742 -0.926607 -0.390673 -1.14440 -1.93764 0.695396 -0.563676  1.61072 -0.304340 -0.346220 -0.890666  1.33134
    ## iter: 1  value: -283.2905 mgc: 15.77611 ustep: 1 
    ## iter: 2  value: -283.4966 mgc: 0.7222668 ustep: 1 
    ## iter: 3  value: -283.4967 mgc: 0.01167453 ustep: 1 
    ## iter: 4  value: -283.4967 mgc: 2.119644e-05 ustep: 1 
    ## iter: 5  mgc: 2.352245e-10 
    ## iter: 1  mgc: 2.352245e-10 
    ## outer mgc:  117.5157 
    ##   7:     991.09531: -5.74038 -6.35642 -5.41364 -5.13257 -5.14661 -5.28979 -5.35401 -5.40819 -5.69395 -7.23881 -5.99112 -5.35419 -5.21158 -5.23842 -5.34949 -5.67841 -1.51275 -0.872113 -0.344237 -1.20491 -1.97581 0.671509 -0.103299  1.76459 -0.614843 -0.252634 -0.988250  1.31002
    ## iter: 1  value: -236.3314 mgc: 9.878104 ustep: 1 
    ## iter: 2  value: -236.6086 mgc: 0.5914729 ustep: 1 
    ## iter: 3  value: -236.6088 mgc: 0.03956594 ustep: 1 
    ## iter: 4  value: -236.6088 mgc: 8.25157e-05 ustep: 1 
    ## iter: 5  mgc: 8.851274e-09 
    ## iter: 1  mgc: 8.851274e-09 
    ## outer mgc:  104.3559 
    ##   8:     950.22331: -5.84683 -6.49416 -5.61048 -5.19813 -5.13038 -5.25540 -5.37572 -5.44322 -5.77067 -7.78308 -6.26769 -5.49634 -5.30406 -5.32699 -5.46123 -5.76690 -1.23913 -0.742391 -0.286016 -1.28967 -1.93722 0.804914 -0.307347  1.90064 -0.0966131 -0.173293 -1.15346  1.24581
    ## iter: 1  value: -493.4577 mgc: 26.55339 ustep: 1 
    ## iter: 2  value: -493.5869 mgc: 0.5678185 ustep: 1 
    ## iter: 3  value: -493.5884 mgc: 0.05742483 ustep: 1 
    ## iter: 4  value: -493.5884 mgc: 0.00189997 ustep: 1 
    ## iter: 5  value: -493.5884 mgc: 7.607017e-07 ustep: 1 
    ## iter: 6  mgc: 4.698464e-13 
    ## iter: 1  mgc: 4.698464e-13 
    ## outer mgc:  118.5337 
    ##   9:     938.44247: -5.96351 -6.65566 -5.64195 -5.37185 -5.27414 -5.21365 -5.38553 -5.42165 -5.84181 -8.17172 -6.51044 -5.62710 -5.37679 -5.39534 -5.55138 -5.82264 -1.42721 -0.489648 -0.307081 -1.67324 -1.99739 0.878825 -0.453592  1.91116 -0.670430 -0.185200 -1.33116  1.36604
    ## iter: 1  value: -458.5913 mgc: 28.81597 ustep: 1 
    ## iter: 2  value: -459.0582 mgc: 1.85646 ustep: 1 
    ## iter: 3  value: -459.0685 mgc: 0.1807534 ustep: 1 
    ## iter: 4  value: -459.0686 mgc: 0.03255408 ustep: 1 
    ## iter: 5  value: -459.0686 mgc: 4.147165e-05 ustep: 1 
    ## iter: 6  mgc: 3.203149e-09 
    ## iter: 1  value: -384.4376 mgc: 7.982544 ustep: 1 
    ## iter: 2  value: -384.4411 mgc: 0.1300622 ustep: 1 
    ## iter: 3  value: -384.4411 mgc: 0.00060682 ustep: 1 
    ## iter: 4  value: -384.4411 mgc: 4.36557e-07 ustep: 1 
    ## iter: 5  mgc: 1.654232e-13 
    ## iter: 1  mgc: 1.654232e-13 
    ## outer mgc:  47.41962 
    ##  10:     910.17948: -5.96655 -6.73612 -5.72688 -5.33726 -5.24875 -5.29323 -5.35390 -5.43634 -5.84957 -8.16766 -6.51421 -5.63884 -5.38572 -5.39290 -5.54890 -5.81696 -1.30079 -0.516761 -0.316727 -1.56232 -1.90387 0.831287 -0.170141  1.90661 -0.362466 -0.179892 -1.26495  1.30214
    ## iter: 1  value: -342.7878 mgc: 12.97541 ustep: 1 
    ## iter: 2  value: -342.8064 mgc: 0.4008851 ustep: 1 
    ## iter: 3  value: -342.8064 mgc: 0.002635188 ustep: 1 
    ## iter: 4  value: -342.8064 mgc: 9.322384e-06 ustep: 1 
    ## iter: 5  mgc: 3.433189e-12 
    ## iter: 1  value: -406.3469 mgc: 5.109367 ustep: 1 
    ## iter: 2  value: -406.3472 mgc: 0.038818 ustep: 1 
    ## iter: 3  value: -406.3472 mgc: 6.389792e-05 ustep: 1 
    ## iter: 4  mgc: 1.738253e-09 
    ## iter: 1  mgc: 1.738253e-09 
    ## outer mgc:  18.84129 
    ##  11:     903.41471: -6.03066 -6.71009 -5.78279 -5.34539 -5.25592 -5.31691 -5.37498 -5.43110 -5.87158 -8.17391 -6.52841 -5.65300 -5.39559 -5.39503 -5.54584 -5.81492 -1.24077 -0.549086 -0.345275 -1.61802 -1.92207 0.914394 -0.290006  1.91407 -0.449030 -0.184498 -1.32086  1.28616
    ## iter: 1  value: -446.3965 mgc: 5.883642 ustep: 1 
    ## iter: 2  value: -446.3969 mgc: 0.0288869 ustep: 1 
    ## iter: 3  value: -446.3969 mgc: 5.259896e-05 ustep: 1 
    ## iter: 4  mgc: 5.304585e-11 
    ## iter: 1  mgc: 5.304585e-11 
    ## outer mgc:  20.94682 
    ##  12:     902.16207: -6.08920 -6.84421 -5.76341 -5.42697 -5.29714 -5.30143 -5.42121 -5.42827 -5.91259 -8.17499 -6.55093 -5.67158 -5.40981 -5.40384 -5.54496 -5.81180 -1.24647 -0.556122 -0.376961 -1.70503 -1.92675 0.887671 -0.219634  1.92450 -0.423030 -0.193412 -1.34392  1.29754
    ## iter: 1  value: -444.9079 mgc: 2.573095 ustep: 1 
    ## iter: 2  value: -444.908 mgc: 0.005778308 ustep: 1 
    ## iter: 3  value: -444.908 mgc: 1.832074e-06 ustep: 1 
    ## iter: 4  mgc: 2.120526e-13 
    ## iter: 1  mgc: 2.120526e-13 
    ## outer mgc:  12.52478 
    ##  13:     898.74995: -6.19666 -6.83167 -5.89723 -5.43617 -5.34875 -5.35949 -5.38211 -5.47508 -5.96955 -8.19827 -6.57537 -5.69384 -5.42535 -5.41341 -5.55009 -5.82064 -1.25003 -0.529843 -0.396593 -1.73406 -1.88533 0.922945 -0.234113  1.93766 -0.432628 -0.197484 -1.37429  1.28518
    ## iter: 1  value: -405.5459 mgc: 2.827346 ustep: 1 
    ## iter: 2  value: -405.546 mgc: 0.02701708 ustep: 1 
    ## iter: 3  value: -405.546 mgc: 1.097338e-05 ustep: 1 
    ## iter: 4  mgc: 6.154151e-10 
    ## iter: 1  value: -434.0291 mgc: 1.651517 ustep: 1 
    ## iter: 2  value: -434.0291 mgc: 0.005213709 ustep: 1 
    ## iter: 3  value: -434.0291 mgc: 5.359948e-07 ustep: 1 
    ## iter: 4  mgc: 2.148941e-13 
    ## iter: 1  mgc: 2.148941e-13 
    ## outer mgc:  8.877455 
    ##  14:     897.63073: -6.23468 -6.86813 -5.86726 -5.48396 -5.34039 -5.35347 -5.43908 -5.45210 -5.98229 -8.21086 -6.58273 -5.69638 -5.42800 -5.41538 -5.55122 -5.82289 -1.22280 -0.537892 -0.396411 -1.73177 -1.87564 0.929346 -0.252574  1.92318 -0.422602 -0.194175 -1.38611  1.27804
    ## iter: 1  value: -440.616 mgc: 0.7600091 ustep: 1 
    ## iter: 2  value: -440.616 mgc: 0.003141951 ustep: 1 
    ## iter: 3  value: -440.616 mgc: 6.116596e-07 ustep: 1 
    ## iter: 4  mgc: 1.814104e-13 
    ## iter: 1  mgc: 1.814104e-13 
    ## outer mgc:  8.755773 
    ##  15:     896.65921: -6.29727 -6.88112 -5.92097 -5.46658 -5.36871 -5.39011 -5.42422 -5.47940 -6.00713 -8.22630 -6.58809 -5.70056 -5.42983 -5.41654 -5.55492 -5.82439 -1.22758 -0.539984 -0.394439 -1.73740 -1.87532 0.929065 -0.241617  1.90676 -0.435562 -0.192127 -1.38513  1.28818
    ## iter: 1  value: -441.6402 mgc: 1.505943 ustep: 1 
    ## iter: 2  value: -441.6402 mgc: 0.00874303 ustep: 1 
    ## iter: 3  value: -441.6402 mgc: 1.550348e-06 ustep: 1 
    ## iter: 4  mgc: 2.031708e-13 
    ## iter: 1  mgc: 2.031708e-13 
    ## outer mgc:  8.734262 
    ##  16:     894.50176: -6.45474 -6.93519 -5.93751 -5.55523 -5.39877 -5.40747 -5.47354 -5.50940 -6.07647 -8.23527 -6.58974 -5.69977 -5.43098 -5.41913 -5.55878 -5.82279 -1.24268 -0.532031 -0.384974 -1.72569 -1.86949 0.899557 -0.255611  1.88026 -0.419643 -0.187815 -1.37280  1.29744
    ## iter: 1  value: -429.49 mgc: 2.814338 ustep: 1 
    ## iter: 2  value: -429.4901 mgc: 0.01429347 ustep: 1 
    ## iter: 3  value: -429.4901 mgc: 6.735764e-06 ustep: 1 
    ## iter: 4  mgc: 1.793993e-10 
    ## iter: 1  mgc: 1.793993e-10 
    ## outer mgc:  14.20766 
    ##  17:     893.24528: -6.60949 -6.95685 -6.00433 -5.54069 -5.46987 -5.42663 -5.53660 -5.50997 -6.14009 -8.23973 -6.59401 -5.70351 -5.43108 -5.41953 -5.55803 -5.83078 -1.20276 -0.540301 -0.388799 -1.72441 -1.87221 0.867142 -0.289607  1.86376 -0.435790 -0.188020 -1.34945  1.27482
    ## iter: 1  value: -438.4498 mgc: 1.565339 ustep: 1 
    ## iter: 2  value: -438.4499 mgc: 0.02546591 ustep: 1 
    ## iter: 3  value: -438.4499 mgc: 3.260203e-05 ustep: 1 
    ## iter: 4  mgc: 4.529066e-11 
    ## iter: 1  mgc: 4.529066e-11 
    ## outer mgc:  14.85407 
    ##  18:     891.18376: -6.75485 -6.99840 -6.01166 -5.58949 -5.44795 -5.53274 -5.50883 -5.54907 -6.19805 -8.23934 -6.60138 -5.70776 -5.43457 -5.41862 -5.55735 -5.83728 -1.18745 -0.546105 -0.400258 -1.74150 -1.88701 0.826397 -0.294797  1.85448 -0.443438 -0.193539 -1.29963  1.26700
    ## iter: 1  value: -471.9113 mgc: 4.330353 ustep: 1 
    ## iter: 2  value: -471.9115 mgc: 0.04088034 ustep: 1 
    ## iter: 3  value: -471.9115 mgc: 4.295611e-05 ustep: 1 
    ## iter: 4  mgc: 6.488864e-09 
    ## iter: 1  mgc: 6.488864e-09 
    ## outer mgc:  10.83876 
    ##  19:     889.05532: -6.89663 -7.02124 -6.03285 -5.61880 -5.50365 -5.47867 -5.57053 -5.57360 -6.24966 -8.23215 -6.60093 -5.70983 -5.43740 -5.42338 -5.55685 -5.82643 -1.24580 -0.535656 -0.406600 -1.76363 -1.89079 0.789954 -0.287437  1.84413 -0.405709 -0.199156 -1.23113  1.30179
    ## iter: 1  value: -441.1542 mgc: 2.242874 ustep: 1 
    ## iter: 2  value: -441.1542 mgc: 0.02359421 ustep: 1 
    ## iter: 3  value: -441.1542 mgc: 3.90801e-06 ustep: 1 
    ## iter: 4  mgc: 4.949369e-11 
    ## iter: 1  mgc: 4.949369e-11 
    ## outer mgc:  11.80475 
    ##  20:     886.60030: -7.04999 -7.04695 -6.07238 -5.64779 -5.52326 -5.51603 -5.57146 -5.61533 -6.30596 -8.23505 -6.60028 -5.70938 -5.43772 -5.42394 -5.55832 -5.82615 -1.20840 -0.532472 -0.402836 -1.74774 -1.85414 0.737036 -0.366771  1.83489 -0.439216 -0.195093 -1.20407  1.27387
    ## iter: 1  value: -452.832 mgc: 2.368296 ustep: 1 
    ## iter: 2  value: -452.832 mgc: 0.006645494 ustep: 1 
    ## iter: 3  value: -452.832 mgc: 9.787787e-07 ustep: 1 
    ## iter: 4  mgc: 2.013945e-13 
    ## iter: 1  mgc: 2.013945e-13 
    ## outer mgc:  13.99485 
    ##  21:     884.42304: -7.19662 -7.10778 -6.11154 -5.67682 -5.53026 -5.57293 -5.62000 -5.60128 -6.36123 -8.23967 -6.60002 -5.70871 -5.43686 -5.42182 -5.55950 -5.83619 -1.21846 -0.535693 -0.397484 -1.75567 -1.86203 0.670660 -0.330073  1.82048 -0.423435 -0.192232 -1.13412  1.28649
    ## iter: 1  value: -474.5936 mgc: 1.397151 ustep: 1 
    ## iter: 2  value: -474.5936 mgc: 0.002600523 ustep: 1 
    ## iter: 3  value: -474.5936 mgc: 1.363248e-07 ustep: 1 
    ## iter: 4  mgc: 2.104983e-13 
    ## iter: 1  mgc: 2.104983e-13 
    ## outer mgc:  8.32765 
    ##  22:     881.85385: -7.36234 -7.12150 -6.13832 -5.70263 -5.59290 -5.58581 -5.62639 -5.63786 -6.41580 -8.23590 -6.59825 -5.70704 -5.43411 -5.42054 -5.55917 -5.83193 -1.21761 -0.543761 -0.397734 -1.77060 -1.88985 0.625330 -0.402604  1.80397 -0.421536 -0.191645 -1.09044  1.29332
    ## iter: 1  value: -446.3208 mgc: 1.266858 ustep: 1 
    ## iter: 2  value: -446.3208 mgc: 0.0047161 ustep: 1 
    ## iter: 3  value: -446.3208 mgc: 7.457757e-07 ustep: 1 
    ## iter: 4  mgc: 1.288794e-12 
    ## iter: 1  mgc: 1.288794e-12 
    ## outer mgc:  14.03024 
    ##  23:     879.62434: -7.52104 -7.16179 -6.16606 -5.76113 -5.61273 -5.60189 -5.64987 -5.67706 -6.47143 -8.24200 -6.60250 -5.70850 -5.43638 -5.42310 -5.55980 -5.82876 -1.20157 -0.534838 -0.399178 -1.74879 -1.85775 0.573989 -0.375174  1.79851 -0.432338 -0.193730 -1.01663  1.27362
    ## iter: 1  value: -467.2836 mgc: 2.006525 ustep: 1 
    ## iter: 2  value: -467.2836 mgc: 0.004458084 ustep: 1 
    ## iter: 3  value: -467.2836 mgc: 1.369824e-06 ustep: 1 
    ## iter: 4  mgc: 5.432583e-12 
    ## iter: 1  mgc: 5.432583e-12 
    ## outer mgc:  8.498484 
    ##  24:     876.95188: -7.67405 -7.20142 -6.22516 -5.77597 -5.62442 -5.64080 -5.69261 -5.68448 -6.52457 -8.23905 -6.60202 -5.71081 -5.43910 -5.42393 -5.55919 -5.83153 -1.22970 -0.525768 -0.401858 -1.76300 -1.86142 0.506850 -0.451098  1.78615 -0.426534 -0.196687 -0.979838  1.28539
    ## iter: 1  value: -462.543 mgc: 1.779934 ustep: 1 
    ## iter: 2  value: -462.543 mgc: 0.004254245 ustep: 1 
    ## iter: 3  value: -462.543 mgc: 3.430857e-07 ustep: 1 
    ## iter: 4  mgc: 1.849632e-13 
    ## iter: 1  mgc: 1.849632e-13 
    ## outer mgc:  12.864 
    ##  25:     874.74766: -7.82201 -7.27662 -6.23393 -5.80546 -5.68737 -5.66688 -5.69442 -5.71726 -6.57806 -8.23917 -6.60159 -5.70963 -5.43657 -5.42299 -5.56097 -5.83381 -1.20979 -0.539999 -0.396897 -1.75864 -1.86292 0.438860 -0.428987  1.77336 -0.426042 -0.192573 -0.908404  1.28663
    ## iter: 1  value: -475.1547 mgc: 1.324413 ustep: 1 
    ## iter: 2  value: -475.1547 mgc: 0.002412925 ustep: 1 
    ## iter: 3  value: -475.1547 mgc: 1.271808e-07 ustep: 1 
    ## iter: 4  mgc: 1.854072e-13 
    ## iter: 1  mgc: 1.854072e-13 
    ## outer mgc:  10.46806 
    ##  26:     872.08462: -7.98681 -7.26516 -6.29614 -5.85236 -5.70274 -5.69547 -5.73143 -5.72558 -6.63259 -8.24417 -6.60252 -5.70955 -5.43730 -5.42362 -5.56188 -5.83614 -1.20641 -0.543044 -0.394809 -1.77050 -1.87522 0.392152 -0.490355  1.76463 -0.429822 -0.191058 -0.854385  1.28795
    ## iter: 1  value: -467.3073 mgc: 1.600975 ustep: 1 
    ## iter: 2  value: -467.3073 mgc: 0.002103773 ustep: 1 
    ## iter: 3  value: -467.3073 mgc: 2.825293e-07 ustep: 1 
    ## iter: 4  mgc: 1.736389e-13 
    ## iter: 1  mgc: 1.736389e-13 
    ## outer mgc:  12.53825 
    ##  27:     869.85592: -8.12535 -7.36236 -6.31538 -5.88748 -5.73340 -5.72522 -5.75307 -5.75196 -6.68864 -8.24197 -6.60300 -5.71049 -5.43844 -5.42453 -5.56265 -5.83382 -1.22039 -0.529326 -0.394102 -1.75780 -1.85722 0.317390 -0.479441  1.75416 -0.422285 -0.192389 -0.783702  1.28594
    ## iter: 1  value: -480.4991 mgc: 1.269445 ustep: 1 
    ## iter: 2  value: -480.4991 mgc: 0.01495639 ustep: 1 
    ## iter: 3  value: -480.4991 mgc: 4.662142e-06 ustep: 1 
    ## iter: 4  mgc: 8.322232e-13 
    ## iter: 1  mgc: 8.322232e-13 
    ## outer mgc:  11.6355 
    ##  28:     865.45741: -8.44094 -7.43032 -6.42098 -5.93660 -5.80312 -5.77058 -5.81330 -5.78826 -6.80380 -8.24579 -6.60683 -5.71383 -5.44034 -5.42629 -5.56252 -5.83788 -1.20661 -0.531737 -0.399939 -1.77731 -1.86744 0.190961 -0.594660  1.72672 -0.434515 -0.196674 -0.647221  1.27828
    ## iter: 1  value: -483.2659 mgc: 2.755139 ustep: 1 
    ## iter: 2  value: -483.2659 mgc: 0.01403475 ustep: 1 
    ## iter: 3  value: -483.2659 mgc: 8.610729e-06 ustep: 1 
    ## iter: 4  mgc: 4.887868e-12 
    ## iter: 1  mgc: 4.887868e-12 
    ## outer mgc:  27.39994 
    ##  29:     864.50188: -8.72025 -7.47061 -6.52302 -6.08814 -5.83790 -5.84194 -5.82886 -5.82587 -6.93379 -8.24559 -6.60304 -5.71047 -5.44025 -5.42679 -5.56638 -5.84875 -1.18748 -0.564778 -0.390008 -1.77733 -1.87671 0.0811845 -0.533130  1.69926 -0.437937 -0.187557 -0.458536  1.30251
    ## iter: 1  value: -486.7831 mgc: 4.66977 ustep: 1 
    ## iter: 2  value: -486.7833 mgc: 0.06741823 ustep: 1 
    ## iter: 3  value: -486.7833 mgc: 5.283589e-05 ustep: 1 
    ## iter: 4  mgc: 2.752622e-10 
    ## iter: 1  mgc: 2.752622e-10 
    ## outer mgc:  16.77296 
    ##  30:     862.46227: -8.85748 -7.70741 -6.57000 -6.16005 -5.96007 -5.89090 -5.85543 -5.82654 -7.09757 -8.25193 -6.60296 -5.71176 -5.43867 -5.42716 -5.57552 -5.85132 -1.23594 -0.541893 -0.363465 -1.76269 -1.85009 0.0470620 -0.711176  1.65088 -0.397234 -0.173597 -0.305292  1.31778
    ## iter: 1  value: -433.79 mgc: 3.635606 ustep: 1 
    ## iter: 2  value: -433.7912 mgc: 0.08531522 ustep: 1 
    ## iter: 3  value: -433.7912 mgc: 0.0003081052 ustep: 1 
    ## iter: 4  value: -433.7912 mgc: 4.333826e-07 ustep: 1 
    ## iter: 5  mgc: 1.837419e-13 
    ## iter: 1  value: -468.055 mgc: 1.951739 ustep: 1 
    ## iter: 2  value: -468.055 mgc: 0.01468548 ustep: 1 
    ## iter: 3  value: -468.055 mgc: 7.235221e-06 ustep: 1 
    ## iter: 4  mgc: 1.539735e-10 
    ## iter: 1  mgc: 1.539735e-10 
    ## outer mgc:  15.17279 
    ##  31:     861.29727: -8.88604 -7.63810 -6.64875 -6.11437 -5.95573 -5.88709 -5.88520 -5.84104 -7.13402 -8.27009 -6.61388 -5.72100 -5.44578 -5.43125 -5.57486 -5.84217 -1.20414 -0.536185 -0.375510 -1.75690 -1.84482 0.0397531 -0.634948  1.65621 -0.467557 -0.178561 -0.300667  1.28958
    ## iter: 1  value: -488.4096 mgc: 2.471873 ustep: 1 
    ## iter: 2  value: -488.4096 mgc: 0.01074389 ustep: 1 
    ## iter: 3  value: -488.4096 mgc: 2.528684e-06 ustep: 1 
    ## iter: 4  mgc: 3.901324e-13 
    ## iter: 1  mgc: 3.901324e-13 
    ## outer mgc:  8.165422 
    ##  32:     860.16359: -8.90862 -7.64357 -6.60017 -6.11237 -5.92290 -5.88435 -5.91228 -5.88866 -7.23255 -8.27543 -6.62994 -5.73148 -5.45592 -5.43666 -5.56813 -5.83129 -1.20371 -0.531403 -0.408544 -1.76927 -1.88683 -0.000914210 -0.659850  1.64028 -0.409874 -0.196725 -0.358035  1.28043
    ## iter: 1  value: -482.0901 mgc: 1.945921 ustep: 1 
    ## iter: 2  value: -482.0901 mgc: 0.005008009 ustep: 1 
    ## iter: 3  value: -482.0901 mgc: 1.889483e-07 ustep: 1 
    ## iter: 4  mgc: 1.829648e-13 
    ## iter: 1  mgc: 1.829648e-13 
    ## outer mgc:  12.42462 
    ##  33:     859.82313: -8.92013 -7.66309 -6.57453 -6.11823 -5.93854 -5.91083 -5.88913 -5.84277 -7.35466 -8.29127 -6.63743 -5.73585 -5.45784 -5.44100 -5.58089 -5.88875 -1.21281 -0.518490 -0.389391 -1.77951 -1.84578 0.0296436 -0.652861  1.63955 -0.458978 -0.194802 -0.382871  1.28712
    ## iter: 1  value: -480.2444 mgc: 1.092497 ustep: 1 
    ## iter: 2  value: -480.2444 mgc: 0.005566471 ustep: 1 
    ## iter: 3  value: -480.2444 mgc: 6.805535e-07 ustep: 1 
    ## iter: 4  mgc: 1.727507e-13 
    ## iter: 1  mgc: 1.727507e-13 
    ## outer mgc:  6.617529 
    ##  34:     858.96344: -8.91402 -7.66979 -6.62478 -6.12682 -5.95435 -5.88090 -5.87365 -5.84905 -7.48917 -8.28713 -6.62209 -5.72430 -5.44959 -5.43977 -5.58878 -5.84845 -1.20677 -0.538764 -0.370090 -1.77353 -1.83922 0.0669086 -0.642523  1.62036 -0.414782 -0.179005 -0.402344  1.30432
    ## iter: 1  value: -493.5361 mgc: 1.343101 ustep: 1 
    ## iter: 2  value: -493.5361 mgc: 0.003237306 ustep: 1 
    ## iter: 3  value: -493.5361 mgc: 1.581496e-07 ustep: 1 
    ## iter: 4  mgc: 2.435829e-13 
    ## iter: 1  mgc: 2.435829e-13 
    ## outer mgc:  10.36459 
    ##  35:     858.49567: -8.91074 -7.68429 -6.63949 -6.14307 -5.92659 -5.89505 -5.89356 -5.85550 -7.63441 -8.29329 -6.62844 -5.72966 -5.45217 -5.43353 -5.57369 -5.81732 -1.20525 -0.535591 -0.393918 -1.77849 -1.87639 0.0652895 -0.646418  1.58007 -0.453857 -0.177444 -0.391037  1.29226
    ## iter: 1  value: -486.3598 mgc: 0.9217354 ustep: 1 
    ## iter: 2  value: -486.3598 mgc: 0.003510029 ustep: 1 
    ## iter: 3  value: -486.3598 mgc: 6.481768e-07 ustep: 1 
    ## iter: 4  mgc: 2.020606e-13 
    ## iter: 1  mgc: 2.020606e-13 
    ## outer mgc:  4.430604 
    ##  36:     857.67546: -8.93460 -7.66121 -6.61679 -6.13875 -5.95123 -5.89979 -5.90940 -5.86204 -7.77991 -8.29072 -6.63922 -5.73707 -5.45564 -5.43092 -5.55863 -5.85669 -1.20616 -0.524274 -0.416157 -1.76853 -1.87659 0.0456717 -0.642266  1.54190 -0.419930 -0.191740 -0.392289  1.27382
    ## iter: 1  value: -491.6588 mgc: 1.501745 ustep: 1 
    ## iter: 2  value: -491.6588 mgc: 0.005462672 ustep: 1 
    ## iter: 3  value: -491.6588 mgc: 8.7422e-07 ustep: 1 
    ## iter: 4  mgc: 1.538216e-12 
    ## iter: 1  mgc: 1.538216e-12 
    ## outer mgc:  8.009179 
    ##  37:     857.10175: -8.93987 -7.66835 -6.60398 -6.12324 -5.94823 -5.90329 -5.89001 -5.88933 -7.93148 -8.28918 -6.63595 -5.73501 -5.45923 -5.44491 -5.58553 -5.86017 -1.21156 -0.534882 -0.380040 -1.78132 -1.85098 0.0389401 -0.650506  1.52488 -0.449169 -0.198749 -0.400452  1.30177
    ## iter: 1  value: -480.3194 mgc: 0.5537243 ustep: 1 
    ## iter: 2  value: -480.3194 mgc: 0.002321578 ustep: 1 
    ## iter: 3  value: -480.3194 mgc: 2.757185e-07 ustep: 1 
    ## iter: 4  mgc: 1.716405e-13 
    ## iter: 1  mgc: 1.716405e-13 
    ## outer mgc:  4.512971 
    ##  38:     856.37153: -8.94216 -7.67883 -6.61443 -6.12499 -5.93606 -5.89970 -5.90809 -5.85304 -8.08948 -8.28734 -6.62502 -5.72721 -5.45575 -5.44811 -5.60058 -5.85307 -1.19791 -0.534767 -0.367918 -1.77450 -1.83727 0.0369022 -0.648225  1.49655 -0.420085 -0.182479 -0.402924  1.29942
    ## iter: 1  value: -496.4149 mgc: 1.030079 ustep: 1 
    ## iter: 2  value: -496.4149 mgc: 0.00302513 ustep: 1 
    ## iter: 3  value: -496.4149 mgc: 2.881731e-07 ustep: 1 
    ## iter: 4  mgc: 1.945111e-13 
    ## iter: 1  mgc: 1.945111e-13 
    ## outer mgc:  4.639735 
    ##  39:     855.55497: -8.93813 -7.67326 -6.62675 -6.13680 -5.95072 -5.89126 -5.88320 -5.84991 -8.24595 -8.29097 -6.62529 -5.72654 -5.45067 -5.43716 -5.58202 -5.85677 -1.21053 -0.525898 -0.396178 -1.78317 -1.86622 0.0477774 -0.639398  1.46291 -0.437823 -0.174331 -0.398773  1.29222
    ## iter: 1  value: -480.7981 mgc: 0.6483375 ustep: 1 
    ## iter: 2  value: -480.7981 mgc: 0.007809439 ustep: 1 
    ## iter: 3  value: -480.7981 mgc: 3.936825e-06 ustep: 1 
    ## iter: 4  mgc: 4.030555e-11 
    ## iter: 1  mgc: 4.030555e-11 
    ## outer mgc:  5.46702 
    ##  40:     854.86424: -8.93783 -7.67635 -6.61841 -6.14067 -5.94472 -5.90015 -5.89310 -5.86269 -8.40635 -8.29236 -6.63929 -5.73692 -5.45558 -5.43186 -5.56185 -5.84303 -1.20019 -0.531854 -0.399329 -1.76501 -1.85167 0.0588394 -0.653301  1.43435 -0.417617 -0.196835 -0.394736  1.28367
    ## iter: 1  value: -492.9973 mgc: 0.3475762 ustep: 1 
    ## iter: 2  value: -492.9973 mgc: 0.001630866 ustep: 1 
    ## iter: 3  value: -492.9973 mgc: 2.9009e-08 ustep: 1 
    ## iter: 4  mgc: 1.802725e-13 
    ## iter: 1  value: -491.9218 mgc: 0.5843398 ustep: 1 
    ## iter: 2  value: -491.9218 mgc: 0.001054466 ustep: 1 
    ## iter: 3  value: -491.9218 mgc: 5.300593e-08 ustep: 1 
    ## iter: 4  mgc: 2.278178e-13 
    ## iter: 1  value: -485.5055 mgc: 2.735639 ustep: 1 
    ## iter: 2  value: -485.5056 mgc: 0.02538362 ustep: 1 
    ## iter: 3  value: -485.5056 mgc: 3.261942e-05 ustep: 1 
    ## iter: 4  mgc: 8.39263e-10 
    ## iter: 1  value: -472.2432 mgc: 3.595665 ustep: 1 
    ## iter: 2  value: -472.2437 mgc: 0.05819118 ustep: 1 
    ## iter: 3  value: -472.2437 mgc: 0.0001900363 ustep: 1 
    ## iter: 4  mgc: 9.495486e-09 
    ## iter: 1  mgc: 8.39263e-10 
    ## outer mgc:  18.52843 
    ##  41:     849.00497: -8.96696 -7.65113 -6.54101 -6.09168 -5.92222 -5.96208 -6.02957 -5.90100 -9.99698 -8.26426 -6.66429 -5.76012 -5.48768 -5.46844 -5.60275 -5.85971 -1.17477 -0.573374 -0.308218 -1.76193 -1.86411 -0.00341850 -0.668717  1.05440 -0.456535 -0.236013 -0.391500  1.27320
    ## iter: 1  value: -497.075 mgc: 4.543598 ustep: 1 
    ## iter: 2  value: -497.0753 mgc: 0.05256394 ustep: 1 
    ## iter: 3  value: -497.0753 mgc: 4.437884e-05 ustep: 1 
    ## iter: 4  mgc: 3.035333e-09 
    ## iter: 1  value: -420.7291 mgc: 5.548623 ustep: 1 
    ## iter: 2  value: -420.7357 mgc: 0.2270803 ustep: 1 
    ## iter: 3  value: -420.7357 mgc: 0.001852666 ustep: 1 
    ## iter: 4  value: -420.7357 mgc: 1.789017e-07 ustep: 1 
    ## iter: 5  mgc: 1.919576e-13 
    ## iter: 1  mgc: 3.035333e-09 
    ## outer mgc:  12.3909 
    ##  42:     839.87629: -8.94661 -7.64275 -6.55497 -6.05937 -5.90426 -5.96236 -6.03384 -5.95943 -11.5978 -8.26300 -6.64213 -5.74799 -5.48975 -5.49125 -5.64783 -5.89422 -1.22202 -0.549977 -0.322463 -1.75057 -1.83067 -0.0425013 -0.648064 0.663845 -0.428489 -0.232924 -0.372586  1.29995
    ## iter: 1  value: -484.0223 mgc: 20.16114 ustep: 1 
    ## iter: 2  value: -484.4422 mgc: 3.55198 ustep: 1 
    ## iter: 3  value: -484.4453 mgc: 0.2372659 ustep: 1 
    ## iter: 4  value: -484.4453 mgc: 0.001725821 ustep: 1 
    ## iter: 5  value: -484.4453 mgc: 9.037881e-07 ustep: 1 
    ## iter: 6  mgc: 2.4869e-13 
    ## iter: 1  value: -516.0326 mgc: 1.478485 ustep: 1 
    ## iter: 2  value: -516.0326 mgc: 0.01965321 ustep: 1 
    ## iter: 3  value: -516.0326 mgc: 1.173543e-05 ustep: 1 
    ## iter: 4  mgc: 3.788969e-12 
    ## iter: 1  mgc: 3.788969e-12 
    ## outer mgc:  10.64006 
    ##  43:     838.32300: -8.93379 -7.64644 -6.58553 -6.10262 -5.96378 -5.92861 -5.93217 -5.96093 -11.6264 -8.27948 -6.63475 -5.73726 -5.47123 -5.46952 -5.62321 -5.88108 -1.21062 -0.548327 -0.363829 -1.76248 -1.87424 -0.00929569 -0.664869 0.657882 -0.441085 -0.201748 -0.378607  1.29767
    ## iter: 1  value: -494.6589 mgc: 0.9707429 ustep: 1 
    ## iter: 2  value: -494.6589 mgc: 0.02148832 ustep: 1 
    ## iter: 3  value: -494.6589 mgc: 1.595398e-05 ustep: 1 
    ## iter: 4  mgc: 8.498091e-12 
    ## iter: 1  value: -505.31 mgc: 0.5527538 ustep: 1 
    ## iter: 2  value: -505.31 mgc: 0.005859253 ustep: 1 
    ## iter: 3  value: -505.31 mgc: 1.170885e-06 ustep: 1 
    ## iter: 4  mgc: 1.780798e-13 
    ## iter: 1  mgc: 1.780798e-13 
    ## outer mgc:  5.814734 
    ##  44:     837.81108: -8.92995 -7.65622 -6.59433 -6.12592 -5.94684 -5.92051 -5.95853 -5.90970 -11.6426 -8.28431 -6.63380 -5.73561 -5.46792 -5.46237 -5.61292 -5.87862 -1.20609 -0.541002 -0.371841 -1.75224 -1.86430 0.000782725 -0.641408 0.654934 -0.420672 -0.195441 -0.374754  1.29179
    ## iter: 1  value: -515.9933 mgc: 0.5645966 ustep: 1 
    ## iter: 2  value: -515.9933 mgc: 0.001833065 ustep: 1 
    ## iter: 3  value: -515.9933 mgc: 7.230255e-08 ustep: 1 
    ## iter: 4  mgc: 2.459144e-13 
    ## iter: 1  mgc: 2.459144e-13 
    ## outer mgc:  6.896226 
    ##  45:     837.52597: -8.92951 -7.66106 -6.61077 -6.12318 -5.95395 -5.92669 -5.92403 -5.90676 -11.6927 -8.28928 -6.63375 -5.73505 -5.46403 -5.45516 -5.60360 -5.86953 -1.21132 -0.536303 -0.378800 -1.76208 -1.87353 0.0103218 -0.667171 0.644156 -0.447656 -0.191776 -0.384913  1.29513
    ## iter: 1  value: -508.135 mgc: 0.5151438 ustep: 1 
    ## iter: 2  value: -508.135 mgc: 0.002048142 ustep: 1 
    ## iter: 3  value: -508.135 mgc: 9.614659e-08 ustep: 1 
    ## iter: 4  mgc: 2.078338e-13 
    ## iter: 1  mgc: 2.078338e-13 
    ## outer mgc:  2.918698 
    ##  46:     837.16540: -8.93077 -7.66709 -6.60834 -6.13084 -5.95514 -5.91605 -5.92868 -5.89138 -11.7598 -8.29238 -6.63464 -5.73471 -5.46225 -5.45201 -5.59867 -5.86580 -1.20456 -0.535152 -0.379057 -1.75530 -1.86704 0.0125318 -0.646797 0.629500 -0.424401 -0.190076 -0.381590  1.29189
    ## iter: 1  value: -514.7539 mgc: 0.3451396 ustep: 1 
    ## iter: 2  value: -514.7539 mgc: 0.0004824774 ustep: 1 
    ## iter: 3  mgc: 6.897312e-09 
    ## iter: 1  mgc: 6.897312e-09 
    ## outer mgc:  4.915709 
    ##  47:     836.95450: -8.93366 -7.66840 -6.61494 -6.13335 -5.95340 -5.91558 -5.91692 -5.88595 -11.8323 -8.29577 -6.63551 -5.73481 -5.46078 -5.44863 -5.59361 -5.86223 -1.20765 -0.533618 -0.381436 -1.76176 -1.87191 0.0167663 -0.657951 0.614918 -0.442969 -0.189215 -0.387440  1.29466
    ## iter: 1  value: -506.8958 mgc: 0.6706878 ustep: 1 
    ## iter: 2  value: -506.8958 mgc: 0.0008778012 ustep: 1 
    ## iter: 3  value: -506.8958 mgc: 4.738724e-08 ustep: 1 
    ## iter: 4  mgc: 2.033929e-13 
    ## iter: 1  mgc: 2.033929e-13 
    ## outer mgc:  3.019113 
    ##  48:     836.67977: -8.93767 -7.67362 -6.60811 -6.13239 -5.95571 -5.90907 -5.92002 -5.87782 -11.9853 -8.29717 -6.63691 -5.73514 -5.46037 -5.44816 -5.59310 -5.86168 -1.19624 -0.535862 -0.376839 -1.75626 -1.86680 0.0141532 -0.647326 0.580987 -0.424117 -0.188009 -0.385546  1.29017
    ## iter: 1  value: -515.9098 mgc: 2.02732 ustep: 1 
    ## iter: 2  value: -515.9098 mgc: 0.007635654 ustep: 1 
    ## iter: 3  value: -515.9098 mgc: 3.768694e-06 ustep: 1 
    ## iter: 4  mgc: 4.964917e-13 
    ## iter: 1  mgc: 4.964917e-13 
    ## outer mgc:  5.822163 
    ##  49:     836.63194: -8.98165 -7.67866 -6.60669 -6.12723 -5.94328 -5.90272 -5.90499 -5.85559 -12.1158 -8.28399 -6.64995 -5.74909 -5.46526 -5.43432 -5.55695 -5.83689 -1.22144 -0.523620 -0.378505 -1.77405 -1.85397 0.0398464 -0.646920 0.581245 -0.444755 -0.204739 -0.400640  1.28835
    ## iter: 1  value: -518.9818 mgc: 2.820262 ustep: 1 
    ## iter: 2  value: -518.9818 mgc: 0.006942866 ustep: 1 
    ## iter: 3  value: -518.9818 mgc: 2.02461e-06 ustep: 1 
    ## iter: 4  mgc: 2.110256e-13 
    ## iter: 1  value: -513.0139 mgc: 1.685911 ustep: 1 
    ## iter: 2  value: -513.0139 mgc: 0.002131297 ustep: 1 
    ## iter: 3  value: -513.0139 mgc: 1.402307e-07 ustep: 1 
    ## iter: 4  mgc: 2.235989e-13 
    ## iter: 1  mgc: 2.235989e-13 
    ## outer mgc:  3.05949 
    ##  50:     836.45874: -8.98236 -7.68805 -6.62651 -6.12854 -5.93669 -5.89421 -5.89001 -5.86530 -12.1605 -8.29473 -6.64217 -5.74029 -5.46030 -5.43737 -5.56777 -5.86089 -1.20316 -0.539523 -0.388789 -1.76997 -1.86098 0.0368796 -0.648593 0.580736 -0.423328 -0.198526 -0.410352  1.28986
    ## iter: 1  value: -510.2021 mgc: 0.6331233 ustep: 1 
    ## iter: 2  value: -510.2021 mgc: 0.001059391 ustep: 1 
    ## iter: 3  value: -510.2021 mgc: 7.593108e-08 ustep: 1 
    ## iter: 4  mgc: 1.613154e-13 
    ## iter: 1  mgc: 1.613154e-13 
    ## outer mgc:  3.706926 
    ##  51:     836.44063: -8.97312 -7.69083 -6.62436 -6.14274 -5.95837 -5.90106 -5.90452 -5.87455 -12.1993 -8.32162 -6.64026 -5.73309 -5.45616 -5.44622 -5.59524 -5.84810 -1.20457 -0.525488 -0.396469 -1.76468 -1.86070 0.0312375 -0.642554 0.579456 -0.439829 -0.183599 -0.410159  1.28842
    ## iter: 1  value: -519.4318 mgc: 1.052099 ustep: 1 
    ## iter: 2  value: -519.4318 mgc: 0.003838865 ustep: 1 
    ## iter: 3  value: -519.4318 mgc: 3.548913e-07 ustep: 1 
    ## iter: 4  mgc: 4.721223e-13 
    ## iter: 1  value: -514.4172 mgc: 0.5529981 ustep: 1 
    ## iter: 2  value: -514.4172 mgc: 0.0006203732 ustep: 1 
    ## iter: 3  mgc: 8.466483e-09 
    ## iter: 1  mgc: 8.466483e-09 
    ## outer mgc:  3.524607 
    ##  52:     836.40889: -8.97283 -7.68934 -6.63176 -6.14169 -5.95199 -5.90679 -5.90299 -5.87141 -12.2000 -8.31805 -6.64076 -5.73477 -5.45737 -5.44474 -5.59077 -5.85270 -1.20875 -0.527397 -0.393531 -1.76602 -1.86546 0.0325346 -0.645106 0.582189 -0.422292 -0.185067 -0.410263  1.29277
    ## iter: 1  value: -514.5629 mgc: 0.2836107 ustep: 1 
    ## iter: 2  value: -514.5629 mgc: 0.0003667796 ustep: 1 
    ## iter: 3  mgc: 2.807846e-09 
    ## iter: 1  mgc: 2.807846e-09 
    ## outer mgc:  2.081726 
    ##  53:     836.39129: -8.97061 -7.69495 -6.63598 -6.14372 -5.95118 -5.90300 -5.90467 -5.87293 -12.2070 -8.31109 -6.64208 -5.73838 -5.46015 -5.44319 -5.58267 -5.86104 -1.20539 -0.529746 -0.388082 -1.76427 -1.86826 0.0352766 -0.642261 0.582719 -0.435838 -0.187129 -0.409790  1.29533
    ## iter: 1  value: -512.8415 mgc: 0.100414 ustep: 1 
    ## iter: 2  value: -512.8415 mgc: 0.0008046545 ustep: 1 
    ## iter: 3  value: -512.8415 mgc: 2.036038e-08 ustep: 1 
    ## mgc: 1.754152e-13 
    ## iter: 1  mgc: 1.754152e-13 
    ## outer mgc:  1.319062 
    ##  54:     836.38944: -8.97592 -7.69336 -6.63428 -6.14384 -5.95847 -5.90276 -5.89797 -5.86916 -12.1940 -8.30589 -6.64245 -5.74064 -5.46171 -5.44301 -5.58222 -5.85148 -1.20463 -0.529137 -0.384828 -1.76382 -1.86659 0.0360726 -0.638892 0.591850 -0.430547 -0.184277 -0.413279  1.29322
    ## iter: 1  value: -514.5888 mgc: 0.1704876 ustep: 1 
    ## iter: 2  value: -514.5888 mgc: 7.2239e-05 ustep: 1 
    ## iter: 3  mgc: 1.272014e-10 
    ## iter: 1  mgc: 1.272014e-10 
    ## outer mgc:  1.435867 
    ##  55:     836.38590: -8.97564 -7.69339 -6.63388 -6.14676 -5.95238 -5.90450 -5.90138 -5.86634 -12.1950 -8.30742 -6.64238 -5.73975 -5.46101 -5.44251 -5.58161 -5.85352 -1.20689 -0.529234 -0.386675 -1.76436 -1.86800 0.0363017 -0.646448 0.592215 -0.431409 -0.185676 -0.414496  1.29412
    ## iter: 1  value: -512.8169 mgc: 0.1404433 ustep: 1 
    ## iter: 2  value: -512.8169 mgc: 0.0001481644 ustep: 1 
    ## iter: 3  mgc: 2.210715e-09 
    ## iter: 1  mgc: 2.210715e-09 
    ## outer mgc:  0.3636186 
    ##  56:     836.38151: -8.97671 -7.69372 -6.63445 -6.14300 -5.95270 -5.90336 -5.90125 -5.86761 -12.1943 -8.31101 -6.64214 -5.73681 -5.45760 -5.44040 -5.57931 -5.85366 -1.20641 -0.532293 -0.389766 -1.76217 -1.86601 0.0377855 -0.642793 0.592871 -0.430219 -0.190692 -0.410256  1.29373
    ## iter: 1  value: -513.3529 mgc: 0.2300119 ustep: 1 
    ## iter: 2  value: -513.3529 mgc: 6.349682e-05 ustep: 1 
    ## iter: 3  mgc: 5.411012e-10 
    ## iter: 1  mgc: 5.411012e-10 
    ## outer mgc:  0.3657533 
    ##  57:     836.38077: -8.97580 -7.69372 -6.63362 -6.14279 -5.95298 -5.90233 -5.89972 -5.86988 -12.2007 -8.31116 -6.64294 -5.73841 -5.45919 -5.44143 -5.58070 -5.85518 -1.20637 -0.528732 -0.385732 -1.76382 -1.86884 0.0368832 -0.644093 0.591198 -0.431804 -0.186523 -0.407849  1.28957
    ## iter: 1  value: -513.4184 mgc: 0.1701619 ustep: 1 
    ## iter: 2  value: -513.4184 mgc: 0.0001083383 ustep: 1 
    ## iter: 3  mgc: 4.018581e-10 
    ## iter: 1  mgc: 4.018581e-10 
    ## outer mgc:  0.298017 
    ##  58:     836.37969: -8.97412 -7.69176 -6.63302 -6.14470 -5.95372 -5.90324 -5.90051 -5.86723 -12.2075 -8.30884 -6.64359 -5.74097 -5.46193 -5.44313 -5.58228 -5.85475 -1.20612 -0.530389 -0.388972 -1.76212 -1.86760 0.0337669 -0.644336 0.590261 -0.430351 -0.184910 -0.408275  1.29480
    ## iter: 1  value: -513.6318 mgc: 0.06637338 ustep: 1 
    ## iter: 2  value: -513.6318 mgc: 0.0002323137 ustep: 1 
    ## iter: 3  mgc: 3.324385e-09 
    ## iter: 1  value: -513.1518 mgc: 0.0533108 ustep: 1 
    ## iter: 2  value: -513.1518 mgc: 5.591672e-05 ustep: 1 
    ## iter: 3  mgc: 1.633432e-10 
    ## iter: 1  mgc: 1.633432e-10 
    ## outer mgc:  0.5069147 
    ##  59:     836.37848: -8.97358 -7.69304 -6.63404 -6.14354 -5.95377 -5.90391 -5.90044 -5.86794 -12.2089 -8.30928 -6.64218 -5.73873 -5.45993 -5.44229 -5.58177 -5.85414 -1.20593 -0.529331 -0.388135 -1.76245 -1.86738 0.0342560 -0.643755 0.591386 -0.432280 -0.187286 -0.408807  1.29353
    ## iter: 1  value: -513.3046 mgc: 0.0770968 ustep: 1 
    ## iter: 2  value: -513.3046 mgc: 1.926045e-05 ustep: 1 
    ## iter: 3  mgc: 5.65481e-12 
    ## iter: 1  value: -513.2544 mgc: 0.05489248 ustep: 1 
    ## iter: 2  value: -513.2544 mgc: 5.828261e-06 ustep: 1 
    ## iter: 3  mgc: 7.304157e-13 
    ## iter: 1  mgc: 7.304157e-13 
    ## outer mgc:  0.3618783 
    ##  60:     836.37811: -8.97372 -7.69296 -6.63371 -6.14402 -5.95342 -5.90342 -5.90081 -5.86793 -12.2092 -8.30952 -6.64223 -5.73860 -5.45978 -5.44213 -5.58154 -5.85422 -1.20634 -0.529409 -0.388139 -1.76236 -1.86754 0.0345058 -0.644144 0.591692 -0.430197 -0.187333 -0.408833  1.29349
    ## iter: 1  value: -513.3178 mgc: 0.02900461 ustep: 1 
    ## iter: 2  value: -513.3178 mgc: 2.066661e-06 ustep: 1 
    ## iter: 3  mgc: 9.594547e-13 
    ## iter: 1  mgc: 9.594547e-13 
    ## outer mgc:  0.0972641 
    ##  61:     836.37780: -8.97416 -7.69279 -6.63348 -6.14350 -5.95300 -5.90292 -5.90064 -5.86831 -12.2099 -8.31000 -6.64227 -5.73824 -5.45926 -5.44163 -5.58107 -5.85445 -1.20672 -0.530325 -0.388046 -1.76261 -1.86741 0.0350779 -0.644050 0.592173 -0.431303 -0.187011 -0.408712  1.29307
    ## iter: 1  value: -513.1023 mgc: 0.02846835 ustep: 1 
    ## iter: 2  value: -513.1023 mgc: 9.980508e-06 ustep: 1 
    ## iter: 3  mgc: 1.644307e-11 
    ## iter: 1  mgc: 1.644307e-11 
    ## outer mgc:  0.08452088 
    ##  62:     836.37772: -8.97449 -7.69299 -6.63362 -6.14327 -5.95264 -5.90298 -5.90037 -5.86801 -12.2116 -8.30982 -6.64200 -5.73806 -5.45931 -5.44195 -5.58153 -5.85455 -1.20635 -0.529921 -0.388138 -1.76225 -1.86774 0.0356555 -0.643908 0.592313 -0.430862 -0.187933 -0.408707  1.29265
    ## iter: 1  value: -513.4022 mgc: 0.01872505 ustep: 1 
    ## iter: 2  value: -513.4022 mgc: 1.259664e-06 ustep: 1 
    ## iter: 3  mgc: 1.803002e-13 
    ## iter: 1  mgc: 1.803002e-13 
    ## outer mgc:  0.05660457 
    ##  63:     836.37761: -8.97423 -7.69298 -6.63358 -6.14347 -5.95309 -5.90302 -5.90059 -5.86793 -12.2134 -8.31057 -6.64234 -5.73807 -5.45906 -5.44160 -5.58091 -5.85434 -1.20637 -0.529642 -0.387928 -1.76261 -1.86778 0.0351192 -0.644049 0.592582 -0.430979 -0.187801 -0.409010  1.29324
    ## iter: 1  value: -512.8502 mgc: 0.02314273 ustep: 1 
    ## iter: 2  value: -512.8502 mgc: 7.615463e-06 ustep: 1 
    ## iter: 3  mgc: 3.295614e-12 
    ## iter: 1  value: -513.0261 mgc: 0.01350635 ustep: 1 
    ## iter: 2  value: -513.0261 mgc: 1.097504e-06 ustep: 1 
    ## iter: 3  mgc: 1.862954e-13 
    ## iter: 1  mgc: 1.862954e-13 
    ## outer mgc:  0.1418142 
    ##  64:     836.37760: -8.97428 -7.69297 -6.63359 -6.14368 -5.95276 -5.90308 -5.90038 -5.86807 -12.2137 -8.31039 -6.64236 -5.73818 -5.45919 -5.44161 -5.58092 -5.85430 -1.20642 -0.529679 -0.388112 -1.76213 -1.86749 0.0352345 -0.643592 0.592780 -0.431224 -0.187575 -0.408804  1.29293
    ## iter: 1  value: -513.1846 mgc: 0.007977799 ustep: 1 
    ## iter: 2  value: -513.1846 mgc: 2.67977e-07 ustep: 1 
    ## iter: 3  mgc: 1.702839e-13 
    ## iter: 1  mgc: 1.702839e-13 
    ## outer mgc:  0.03782955 
    ##  65:     836.37754: -8.97428 -7.69297 -6.63363 -6.14356 -5.95289 -5.90293 -5.90048 -5.86800 -12.2138 -8.31036 -6.64236 -5.73820 -5.45920 -5.44161 -5.58092 -5.85430 -1.20657 -0.529714 -0.388133 -1.76223 -1.86765 0.0352600 -0.643965 0.592818 -0.431069 -0.187555 -0.408889  1.29299
    ## iter: 1  value: -513.2401 mgc: 0.003298545 ustep: 1 
    ## iter: 2  value: -513.2401 mgc: 1.527495e-07 ustep: 1 
    ## iter: 3  mgc: 1.993961e-13 
    ## iter: 1  mgc: 1.993961e-13 
    ## outer mgc:  0.03494129 
    ##  66:     836.37752: -8.97432 -7.69303 -6.63361 -6.14350 -5.95291 -5.90287 -5.90045 -5.86794 -12.2143 -8.31026 -6.64236 -5.73826 -5.45924 -5.44160 -5.58092 -5.85430 -1.20669 -0.529850 -0.388183 -1.76223 -1.86777 0.0353262 -0.643943 0.592969 -0.431117 -0.187468 -0.408821  1.29293
    ## iter: 1  value: -513.0798 mgc: 0.006742711 ustep: 1 
    ## iter: 2  value: -513.0798 mgc: 2.165769e-07 ustep: 1 
    ## iter: 3  mgc: 2.318146e-13 
    ## iter: 1  mgc: 2.318146e-13 
    ## outer mgc:  0.0660665 
    ##  67:     836.37752: -8.97438 -7.69294 -6.63363 -6.14357 -5.95277 -5.90294 -5.90037 -5.86796 -12.2147 -8.31024 -6.64236 -5.73826 -5.45926 -5.44160 -5.58092 -5.85429 -1.20658 -0.529874 -0.388170 -1.76209 -1.86765 0.0353487 -0.644034 0.593045 -0.430930 -0.187449 -0.408810  1.29278
    ## iter: 1  value: -513.1825 mgc: 0.003585613 ustep: 1 
    ## iter: 2  value: -513.1825 mgc: 1.416779e-07 ustep: 1 
    ## iter: 3  mgc: 1.851852e-13 
    ## iter: 1  mgc: 1.851852e-13 
    ## outer mgc:  0.02938854 
    ##  68:     836.37749: -8.97435 -7.69296 -6.63364 -6.14354 -5.95291 -5.90286 -5.90043 -5.86795 -12.2151 -8.31018 -6.64234 -5.73824 -5.45923 -5.44159 -5.58089 -5.85431 -1.20669 -0.529936 -0.388124 -1.76219 -1.86771 0.0352769 -0.643996 0.593057 -0.431138 -0.187435 -0.408802  1.29285
    ## iter: 1  value: -513.1934 mgc: 0.005875151 ustep: 1 
    ## iter: 2  value: -513.1934 mgc: 8.023364e-08 ustep: 1 
    ## iter: 3  mgc: 1.495887e-13 
    ## iter: 1  mgc: 1.495887e-13 
    ## outer mgc:  0.07044353 
    ##  69:     836.37748: -8.97435 -7.69304 -6.63357 -6.14353 -5.95283 -5.90294 -5.90041 -5.86795 -12.2156 -8.31020 -6.64235 -5.73825 -5.45924 -5.44158 -5.58089 -5.85429 -1.20672 -0.529933 -0.388129 -1.76217 -1.86773 0.0352904 -0.643959 0.593083 -0.430913 -0.187423 -0.408743  1.29289
    ## iter: 1  value: -513.1715 mgc: 0.004538336 ustep: 1 
    ## iter: 2  value: -513.1715 mgc: 9.424423e-08 ustep: 1 
    ## iter: 3  mgc: 1.834088e-13 
    ## iter: 1  mgc: 1.834088e-13 
    ## outer mgc:  0.0229921 
    ##  70:     836.37746: -8.97436 -7.69299 -6.63362 -6.14352 -5.95289 -5.90289 -5.90042 -5.86797 -12.2161 -8.31018 -6.64235 -5.73827 -5.45926 -5.44160 -5.58091 -5.85431 -1.20663 -0.529929 -0.388125 -1.76216 -1.86773 0.0352400 -0.644030 0.593084 -0.431088 -0.187438 -0.408723  1.29288
    ## iter: 1  value: -513.2201 mgc: 0.01256935 ustep: 1 
    ## iter: 2  value: -513.2201 mgc: 1.630442e-07 ustep: 1 
    ## iter: 3  mgc: 2.153833e-13 
    ## iter: 1  mgc: 2.153833e-13 
    ## outer mgc:  0.03174211 
    ##  71:     836.37746: -8.97438 -7.69302 -6.63360 -6.14358 -5.95283 -5.90286 -5.90045 -5.86789 -12.2166 -8.31023 -6.64237 -5.73826 -5.45926 -5.44161 -5.58092 -5.85429 -1.20684 -0.529885 -0.388144 -1.76216 -1.86775 0.0352761 -0.643916 0.593114 -0.431055 -0.187468 -0.408693  1.29287
    ## iter: 1  value: -513.1702 mgc: 0.009158711 ustep: 1 
    ## iter: 2  value: -513.1702 mgc: 6.267307e-08 ustep: 1 
    ## iter: 3  mgc: 1.709743e-13 
    ## iter: 1  mgc: 1.709743e-13 
    ## outer mgc:  0.01652987 
    ##  72:     836.37744: -8.97440 -7.69301 -6.63362 -6.14351 -5.95287 -5.90289 -5.90041 -5.86795 -12.2171 -8.31021 -6.64236 -5.73826 -5.45925 -5.44161 -5.58092 -5.85431 -1.20671 -0.529939 -0.388152 -1.76214 -1.86773 0.0352527 -0.644017 0.593090 -0.431051 -0.187423 -0.408733  1.29283
    ## iter: 1  value: -513.2115 mgc: 0.002710007 ustep: 1 
    ## iter: 2  mgc: 9.319179e-09 
    ## iter: 1  mgc: 9.319179e-09 
    ## outer mgc:  0.01321559 
    ##  73:     836.37744: -8.97443 -7.69304 -6.63359 -6.14350 -5.95284 -5.90286 -5.90043 -5.86796 -12.2176 -8.31023 -6.64233 -5.73832 -5.45929 -5.44157 -5.58095 -5.85432 -1.20665 -0.529889 -0.388139 -1.76218 -1.86777 0.0352838 -0.643982 0.593104 -0.431077 -0.187466 -0.408642  1.29294
    ## iter: 1  value: -513.1622 mgc: 0.002961538 ustep: 1 
    ## iter: 2  value: -513.1622 mgc: 2.091004e-08 ustep: 1 
    ## mgc: 1.784128e-13 
    ## iter: 1  mgc: 1.784128e-13 
    ## outer mgc:  0.01010346 
    ##  74:     836.37743: -8.97443 -7.69304 -6.63368 -6.14355 -5.95286 -5.90284 -5.90043 -5.86792 -12.2181 -8.31024 -6.64245 -5.73824 -5.45926 -5.44168 -5.58090 -5.85431 -1.20672 -0.529918 -0.388123 -1.76214 -1.86771 0.0352481 -0.644033 0.593108 -0.431096 -0.187463 -0.408704  1.29282
    ## iter: 1  value: -513.1805 mgc: 0.002054056 ustep: 1 
    ## iter: 2  value: -513.1805 mgc: 1.835806e-07 ustep: 1 
    ## iter: 3  mgc: 1.727507e-13 
    ## iter: 1  mgc: 1.727507e-13 
    ## outer mgc:  0.0161008 
    ##  75:     836.37743: -8.97449 -7.69307 -6.63360 -6.14355 -5.95289 -5.90295 -5.90039 -5.86791 -12.2185 -8.31027 -6.64231 -5.73828 -5.45924 -5.44153 -5.58092 -5.85429 -1.20683 -0.530021 -0.388169 -1.76212 -1.86773 0.0352312 -0.643940 0.593043 -0.431070 -0.187361 -0.408822  1.29278
    ## iter: 1  value: -513.1653 mgc: 0.004782384 ustep: 1 
    ## iter: 2  value: -513.1653 mgc: 5.880118e-08 ustep: 1 
    ## iter: 3  mgc: 2.221001e-13 
    ## iter: 1  mgc: 2.221001e-13 
    ## outer mgc:  0.02867337 
    ##  76:     836.37743: -8.97461 -7.69313 -6.63365 -6.14353 -5.95283 -5.90279 -5.90036 -5.86797 -12.2189 -8.31025 -6.64240 -5.73832 -5.45930 -5.44157 -5.58096 -5.85434 -1.20671 -0.529800 -0.388269 -1.76212 -1.86775 0.0353309 -0.643933 0.593160 -0.431015 -0.187430 -0.408750  1.29285
    ## iter: 1  value: -513.2263 mgc: 0.009595126 ustep: 1 
    ## iter: 2  value: -513.2263 mgc: 4.184481e-07 ustep: 1 
    ## iter: 3  mgc: 1.849632e-13 
    ## iter: 1  value: -513.1904 mgc: 0.003005089 ustep: 1 
    ## iter: 2  value: -513.1904 mgc: 3.104819e-08 ustep: 1 
    ## mgc: 1.54099e-13 
    ## iter: 1  mgc: 1.54099e-13 
    ## outer mgc:  0.02265786 
    ##  77:     836.37742: -8.97461 -7.69310 -6.63367 -6.14352 -5.95282 -5.90282 -5.90039 -5.86792 -12.2189 -8.31026 -6.64240 -5.73831 -5.45929 -5.44158 -5.58095 -5.85432 -1.20669 -0.529841 -0.388235 -1.76216 -1.86777 0.0353377 -0.644022 0.593149 -0.431137 -0.187438 -0.408770  1.29285
    ## iter: 1  value: -513.1872 mgc: 0.002259209 ustep: 1 
    ## iter: 2  value: -513.1872 mgc: 1.695066e-08 ustep: 1 
    ## iter: 3  mgc: 1.984801e-13 
    ## iter: 1  mgc: 1.984801e-13 
    ## outer mgc:  0.008596375 
    ##  78:     836.37742: -8.97458 -7.69309 -6.63367 -6.14353 -5.95284 -5.90284 -5.90039 -5.86792 -12.2190 -8.31029 -6.64240 -5.73830 -5.45929 -5.44165 -5.58093 -5.85430 -1.20668 -0.529887 -0.388175 -1.76215 -1.86777 0.0353445 -0.643983 0.593125 -0.431061 -0.187480 -0.408713  1.29285
    ## iter: 1  value: -513.1786 mgc: 0.001393078 ustep: 1 
    ## iter: 2  value: -513.1786 mgc: 1.140271e-08 ustep: 1 
    ## iter: 3  mgc: 2.060574e-13 
    ## iter: 1  mgc: 2.060574e-13 
    ## outer mgc:  0.005080734 
    ##  79:     836.37742: -8.97453 -7.69311 -6.63369 -6.14354 -5.95286 -5.90285 -5.90043 -5.86794 -12.2191 -8.31028 -6.64245 -5.73828 -5.45927 -5.44156 -5.58094 -5.85431 -1.20670 -0.529908 -0.388126 -1.76215 -1.86774 0.0353391 -0.644008 0.593117 -0.431088 -0.187449 -0.408694  1.29285
    ## iter: 1  value: -513.1857 mgc: 0.0008765132 ustep: 1 
    ## iter: 2  mgc: 5.200752e-09 
    ## iter: 1  mgc: 5.200752e-09 
    ## outer mgc:  0.007607946 
    ##  80:     836.37742: -8.97455 -7.69309 -6.63365 -6.14354 -5.95284 -5.90288 -5.90037 -5.86793 -12.2192 -8.31031 -6.64238 -5.73829 -5.45926 -5.44163 -5.58089 -5.85429 -1.20671 -0.529913 -0.388153 -1.76216 -1.86774 0.0353210 -0.644025 0.593114 -0.431093 -0.187444 -0.408705  1.29285
    ## iter: 1  value: -513.1731 mgc: 0.0009448503 ustep: 1 
    ## iter: 2  value: -513.1731 mgc: 1.728217e-08 ustep: 1 
    ## iter: 3  mgc: 1.998401e-13 
    ## iter: 1  mgc: 1.998401e-13 
    ## outer mgc:  0.005849739 
    ##  81:     836.37742: -8.97458 -7.69307 -6.63365 -6.14350 -5.95284 -5.90283 -5.90039 -5.86787 -12.2193 -8.31033 -6.64236 -5.73829 -5.45927 -5.44161 -5.58090 -5.85426 -1.20671 -0.529919 -0.388178 -1.76215 -1.86774 0.0352812 -0.643986 0.593114 -0.431082 -0.187464 -0.408755  1.29281
    ## iter: 1  value: -513.1893 mgc: 0.001410612 ustep: 1 
    ## iter: 2  mgc: 5.879195e-09 
    ## iter: 1  mgc: 5.879195e-09 
    ## outer mgc:  0.005308097 
    ##  82:     836.37742: -8.97458 -7.69309 -6.63364 -6.14352 -5.95284 -5.90285 -5.90038 -5.86789 -12.2194 -8.31028 -6.64246 -5.73825 -5.45923 -5.44164 -5.58093 -5.85428 -1.20670 -0.529912 -0.388194 -1.76214 -1.86778 0.0353238 -0.643971 0.593084 -0.431085 -0.187480 -0.408767  1.29285
    ## iter: 1  value: -513.161 mgc: 0.002435641 ustep: 1 
    ## iter: 2  value: -513.161 mgc: 4.597596e-08 ustep: 1 
    ## mgc: 2.051692e-13 
    ## iter: 1  value: -513.1746 mgc: 0.001299908 ustep: 1 
    ## iter: 2  mgc: 8.51565e-09 
    ## iter: 1  mgc: 8.51565e-09 
    ## outer mgc:  0.00748682 
    ##  83:     836.37742: -8.97457 -7.69309 -6.63366 -6.14352 -5.95284 -5.90284 -5.90038 -5.86791 -12.2195 -8.31029 -6.64243 -5.73827 -5.45925 -5.44162 -5.58092 -5.85428 -1.20670 -0.529905 -0.388172 -1.76214 -1.86775 0.0353337 -0.644010 0.593089 -0.431079 -0.187468 -0.408768  1.29283
    ## iter: 1  value: -513.1851 mgc: 0.001791854 ustep: 1 
    ## iter: 2  mgc: 8.137042e-09 
    ## iter: 1  mgc: 8.137042e-09 
    ## outer mgc:  0.007393095 
    ##  84:     836.37742: -8.97456 -7.69311 -6.63367 -6.14354 -5.95284 -5.90285 -5.90039 -5.86792 -12.2195 -8.31030 -6.64242 -5.73828 -5.45927 -5.44162 -5.58090 -5.85429 -1.20672 -0.529908 -0.388165 -1.76215 -1.86775 0.0353418 -0.643972 0.593097 -0.431094 -0.187464 -0.408745  1.29284
    ## iter: 1  value: -513.1862 mgc: 0.0006465808 ustep: 1 
    ## iter: 2  mgc: 4.432989e-09 
    ## iter: 1  mgc: 4.432989e-09 
    ## outer mgc:  0.002277322 
    ##  85:     836.37742: -8.97458 -7.69311 -6.63368 -6.14356 -5.95286 -5.90286 -5.90039 -5.86791 -12.2195 -8.31031 -6.64242 -5.73830 -5.45926 -5.44160 -5.58092 -5.85429 -1.20671 -0.529907 -0.388173 -1.76217 -1.86774 0.0353375 -0.643998 0.593111 -0.431077 -0.187472 -0.408711  1.29283
    ## iter: 1  value: -513.1759 mgc: 0.001171312 ustep: 1 
    ## iter: 2  mgc: 3.981154e-09 
    ## iter: 1  value: -513.1818 mgc: 0.0004060839 ustep: 1 
    ## iter: 2  mgc: 7.166028e-10 
    ## iter: 1  mgc: 7.166028e-10 
    ## outer mgc:  0.002854282 
    ##  86:     836.37742: -8.97458 -7.69311 -6.63368 -6.14354 -5.95287 -5.90285 -5.90040 -5.86791 -12.2195 -8.31031 -6.64241 -5.73830 -5.45927 -5.44160 -5.58092 -5.85429 -1.20670 -0.529910 -0.388169 -1.76216 -1.86774 0.0353366 -0.644003 0.593108 -0.431090 -0.187465 -0.408716  1.29283
    ## iter: 1  value: -513.1819 mgc: 0.000367342 ustep: 1 
    ## iter: 2  mgc: 1.188607e-09 
    ## iter: 1  mgc: 1.188607e-09 
    ## outer mgc:  0.002402447 
    ##  87:     836.37742: -8.97459 -7.69311 -6.63368 -6.14354 -5.95286 -5.90286 -5.90039 -5.86791 -12.2195 -8.31031 -6.64241 -5.73829 -5.45927 -5.44160 -5.58091 -5.85429 -1.20671 -0.529908 -0.388165 -1.76216 -1.86774 0.0353361 -0.644001 0.593106 -0.431078 -0.187458 -0.408720  1.29284
    ## iter: 1  value: -513.1819 mgc: 0.0003595575 ustep: 1 
    ## iter: 2  mgc: 3.452856e-10 
    ## iter: 1  mgc: 3.452856e-10 
    ## outer mgc:  0.001041169 
    ##  88:     836.37742: -8.97459 -7.69311 -6.63367 -6.14354 -5.95285 -5.90285 -5.90039 -5.86791 -12.2195 -8.31031 -6.64241 -5.73830 -5.45927 -5.44160 -5.58091 -5.85429 -1.20671 -0.529911 -0.388157 -1.76215 -1.86775 0.0353333 -0.643998 0.593103 -0.431087 -0.187462 -0.408730  1.29284
    ## iter: 1  value: -513.1808 mgc: 0.0003055968 ustep: 1 
    ## iter: 2  mgc: 2.913074e-10 
    ## iter: 1  mgc: 2.913074e-10 
    ## outer mgc:  0.000655349 
    ##  89:     836.37742: -8.97458 -7.69311 -6.63367 -6.14353 -5.95285 -5.90285 -5.90039 -5.86791 -12.2196 -8.31031 -6.64241 -5.73829 -5.45927 -5.44160 -5.58091 -5.85429 -1.20670 -0.529911 -0.388164 -1.76216 -1.86774 0.0353373 -0.643999 0.593104 -0.431084 -0.187455 -0.408731  1.29284
    ## iter: 1  value: -513.1826 mgc: 0.0001750429 ustep: 1 
    ## iter: 2  mgc: 1.634078e-10 
    ## iter: 1  mgc: 1.634078e-10 
    ## outer mgc:  0.001419698 
    ##  90:     836.37742: -8.97458 -7.69311 -6.63367 -6.14354 -5.95285 -5.90285 -5.90039 -5.86791 -12.2196 -8.31031 -6.64241 -5.73830 -5.45927 -5.44161 -5.58092 -5.85429 -1.20671 -0.529915 -0.388163 -1.76216 -1.86774 0.0353370 -0.643995 0.593100 -0.431080 -0.187463 -0.408730  1.29284
    ## iter: 1  value: -513.1823 mgc: 0.00015594 ustep: 1 
    ## iter: 2  mgc: 7.545783e-11 
    ## iter: 1  mgc: 7.545783e-11 
    ## outer mgc:  0.0004387092 
    ##  91:     836.37742: -8.97458 -7.69311 -6.63367 -6.14354 -5.95285 -5.90285 -5.90039 -5.86791 -12.2196 -8.31031 -6.64241 -5.73829 -5.45927 -5.44161 -5.58091 -5.85429 -1.20671 -0.529913 -0.388162 -1.76216 -1.86774 0.0353376 -0.643998 0.593100 -0.431085 -0.187460 -0.408730  1.29284
    ## iter: 1  mgc: 7.545783e-11 
    ## iter: 1  mgc: 7.545783e-11 
    ## outer mgc:  0.0004387092 
    ## iter: 1  value: -513.1823 mgc: 0.001926385 ustep: 1 
    ## iter: 2  mgc: 2.706657e-09 
    ## outer mgc:  0.04682573 
    ## iter: 1  value: -513.1824 mgc: 0.001926385 ustep: 1 
    ## iter: 2  mgc: 2.706807e-09 
    ## outer mgc:  0.04743617 
    ## iter: 1  value: -513.1827 mgc: 0.008420329 ustep: 1 
    ## iter: 2  value: -513.1827 mgc: 1.58387e-07 ustep: 1 
    ## iter: 3  mgc: 1.612044e-13 
    ## outer mgc:  0.1938789 
    ## iter: 1  value: -513.1818 mgc: 0.008420329 ustep: 1 
    ## iter: 2  value: -513.1818 mgc: 1.583628e-07 ustep: 1 
    ## iter: 3  mgc: 1.83794e-13 
    ## outer mgc:  0.1932683 
    ## iter: 1  value: -513.1824 mgc: 0.008420329 ustep: 1 
    ## iter: 2  value: -513.1824 mgc: 3.342433e-07 ustep: 1 
    ## iter: 3  mgc: 1.864064e-13 
    ## outer mgc:  0.1989138 
    ## iter: 1  value: -513.1821 mgc: 0.008420329 ustep: 1 
    ## iter: 2  value: -513.1821 mgc: 3.341246e-07 ustep: 1 
    ## iter: 3  mgc: 1.576517e-13 
    ## outer mgc:  0.1992959 
    ## iter: 1  value: -513.1824 mgc: 0.008420329 ustep: 1 
    ## iter: 2  value: -513.1824 mgc: 7.189218e-07 ustep: 1 
    ## iter: 3  mgc: 1.967315e-13 
    ## outer mgc:  0.1980502 
    ## iter: 1  value: -513.182 mgc: 0.008420329 ustep: 1 
    ## iter: 2  value: -513.182 mgc: 7.18444e-07 ustep: 1 
    ## iter: 3  mgc: 1.556533e-13 
    ## outer mgc:  0.198158 
    ## iter: 1  value: -513.1824 mgc: 0.008420329 ustep: 1 
    ## iter: 2  value: -513.1824 mgc: 1.058102e-06 ustep: 1 
    ## iter: 3  mgc: 1.887379e-13 
    ## outer mgc:  0.1967237 
    ## iter: 1  value: -513.182 mgc: 0.008420329 ustep: 1 
    ## iter: 2  value: -513.182 mgc: 1.057273e-06 ustep: 1 
    ## iter: 3  mgc: 2.09166e-13 
    ## outer mgc:  0.1970076 
    ## iter: 1  value: -513.1825 mgc: 0.008420329 ustep: 1 
    ## iter: 2  value: -513.1825 mgc: 1.440575e-06 ustep: 1 
    ## iter: 3  mgc: 1.944001e-13 
    ## outer mgc:  0.1966386 
    ## iter: 1  value: -513.182 mgc: 0.008420329 ustep: 1 
    ## iter: 2  value: -513.182 mgc: 1.439283e-06 ustep: 1 
    ## iter: 3  mgc: 2.058353e-13 
    ## outer mgc:  0.1965573 
    ## iter: 1  value: -513.1824 mgc: 0.008420329 ustep: 1 
    ## iter: 2  value: -513.1824 mgc: 4.713863e-07 ustep: 1 
    ## iter: 3  mgc: 1.834088e-13 
    ## outer mgc:  0.2076293 
    ## iter: 1  value: -513.182 mgc: 0.008420329 ustep: 1 
    ## iter: 2  value: -513.182 mgc: 4.711816e-07 ustep: 1 
    ## iter: 3  mgc: 1.646461e-13 
    ## outer mgc:  0.2078536 
    ## iter: 1  value: -513.183 mgc: 0.004620408 ustep: 1 
    ## iter: 2  value: -513.183 mgc: 1.917677e-06 ustep: 1 
    ## iter: 3  mgc: 2.318146e-13 
    ## outer mgc:  0.1527757 
    ## iter: 1  value: -513.1815 mgc: 0.004620408 ustep: 1 
    ## iter: 2  value: -513.1815 mgc: 1.916385e-06 ustep: 1 
    ## iter: 3  mgc: 1.807443e-13 
    ## outer mgc:  0.1525489 
    ## iter: 1  value: -513.1824 mgc: 0.0003053797 ustep: 1 
    ## iter: 2  mgc: 3.625804e-09 
    ## outer mgc:  0.006968064 
    ## iter: 1  value: -513.1823 mgc: 0.0003053797 ustep: 1 
    ## iter: 2  mgc: 3.625812e-09 
    ## outer mgc:  0.006090645 
    ## iter: 1  value: -513.1828 mgc: 0.002368294 ustep: 1 
    ## iter: 2  value: -513.1828 mgc: 1.35312e-07 ustep: 1 
    ## iter: 3  mgc: 1.84297e-13 
    ## outer mgc:  0.06136524 
    ## iter: 1  value: -513.1818 mgc: 0.002368294 ustep: 1 
    ## iter: 2  value: -513.1818 mgc: 1.353008e-07 ustep: 1 
    ## iter: 3  mgc: 2.038369e-13 
    ## outer mgc:  0.06146084 
    ## iter: 1  value: -513.1828 mgc: 0.002368294 ustep: 1 
    ## iter: 2  value: -513.1828 mgc: 1.351002e-07 ustep: 1 
    ## iter: 3  mgc: 1.797451e-13 
    ## outer mgc:  0.06386249 
    ## iter: 1  value: -513.1818 mgc: 0.002368294 ustep: 1 
    ## iter: 2  value: -513.1818 mgc: 1.350825e-07 ustep: 1 
    ## iter: 3  mgc: 1.925127e-13 
    ## outer mgc:  0.06400554 
    ## iter: 1  value: -513.1828 mgc: 0.002368294 ustep: 1 
    ## iter: 2  value: -513.1828 mgc: 1.202875e-07 ustep: 1 
    ## iter: 3  mgc: 1.612044e-13 
    ## outer mgc:  0.06474313 
    ## iter: 1  value: -513.1818 mgc: 0.002368294 ustep: 1 
    ## iter: 2  value: -513.1818 mgc: 1.202684e-07 ustep: 1 
    ## iter: 3  mgc: 2.131628e-13 
    ## outer mgc:  0.06476348 
    ## iter: 1  value: -513.1829 mgc: 0.002368294 ustep: 1 
    ## iter: 2  value: -513.1829 mgc: 1.354906e-07 ustep: 1 
    ## iter: 3  mgc: 1.884048e-13 
    ## outer mgc:  0.06506037 
    ## iter: 1  value: -513.1817 mgc: 0.002368294 ustep: 1 
    ## iter: 2  value: -513.1817 mgc: 1.354581e-07 ustep: 1 
    ## iter: 3  mgc: 1.847411e-13 
    ## outer mgc:  0.06519613 
    ## iter: 1  value: -513.1829 mgc: 0.002368294 ustep: 1 
    ## iter: 2  value: -513.1829 mgc: 1.687317e-07 ustep: 1 
    ## iter: 3  mgc: 1.993961e-13 
    ## outer mgc:  0.06506954 
    ## iter: 1  value: -513.1817 mgc: 0.002368294 ustep: 1 
    ## iter: 2  value: -513.1817 mgc: 1.686921e-07 ustep: 1 
    ## iter: 3  mgc: 1.738609e-13 
    ## outer mgc:  0.06562735 
    ## iter: 1  value: -513.1829 mgc: 0.002368294 ustep: 1 
    ## iter: 2  value: -513.1829 mgc: 2.261758e-07 ustep: 1 
    ## iter: 3  mgc: 2.229328e-13 
    ## outer mgc:  0.06496697 
    ## iter: 1  value: -513.1817 mgc: 0.002368294 ustep: 1 
    ## iter: 2  value: -513.1817 mgc: 2.261135e-07 ustep: 1 
    ## iter: 3  mgc: 1.816325e-13 
    ## outer mgc:  0.06517176 
    ## iter: 1  value: -513.1834 mgc: 0.002368294 ustep: 1 
    ## iter: 2  value: -513.1834 mgc: 1.478525e-06 ustep: 1 
    ## iter: 3  mgc: 1.851852e-13 
    ## outer mgc:  0.1152349 
    ## iter: 1  value: -513.1811 mgc: 0.002368294 ustep: 1 
    ## iter: 2  value: -513.1811 mgc: 1.477851e-06 ustep: 1 
    ## iter: 3  mgc: 1.714184e-13 
    ## outer mgc:  0.1153617 
    ## iter: 1  value: -512.942 mgc: 0.05536814 ustep: 1 
    ## iter: 2  value: -512.942 mgc: 5.15804e-06 ustep: 1 
    ## iter: 3  mgc: 6.34947e-13 
    ## outer mgc:  0.2144342 
    ## iter: 1  value: -513.4226 mgc: 0.0555161 ustep: 1 
    ## iter: 2  value: -513.4226 mgc: 5.151608e-06 ustep: 1 
    ## iter: 3  mgc: 5.986323e-13 
    ## outer mgc:  0.2148332 
    ## iter: 1  value: -513.1618 mgc: 0.04042378 ustep: 1 
    ## iter: 2  value: -513.1618 mgc: 7.855223e-07 ustep: 1 
    ## iter: 3  mgc: 1.931788e-13 
    ## outer mgc:  0.09272568 
    ## iter: 1  value: -513.2028 mgc: 0.04046423 ustep: 1 
    ## iter: 2  value: -513.2028 mgc: 7.869566e-07 ustep: 1 
    ## iter: 3  mgc: 1.84297e-13 
    ## outer mgc:  0.09273678 
    ## iter: 1  value: -513.1712 mgc: 0.009328381 ustep: 1 
    ## iter: 2  value: -513.1712 mgc: 4.668665e-08 ustep: 1 
    ## iter: 3  mgc: 2.027267e-13 
    ## outer mgc:  0.08402302 
    ## iter: 1  value: -513.1934 mgc: 0.009347056 ustep: 1 
    ## iter: 2  value: -513.1934 mgc: 4.682237e-08 ustep: 1 
    ## iter: 3  mgc: 1.829648e-13 
    ## outer mgc:  0.08412195 
    ## iter: 1  value: -512.7668 mgc: 0.03541212 ustep: 1 
    ## iter: 2  value: -512.7668 mgc: 2.517511e-06 ustep: 1 
    ## iter: 3  mgc: 8.031353e-13 
    ## outer mgc:  0.1187748 
    ## iter: 1  value: -513.5979 mgc: 0.03548301 ustep: 1 
    ## iter: 2  value: -513.5979 mgc: 2.521595e-06 ustep: 1 
    ## iter: 3  mgc: 8.644196e-13 
    ## outer mgc:  0.1190331 
    ## iter: 1  value: -512.8265 mgc: 0.02510941 ustep: 1 
    ## iter: 2  value: -512.8265 mgc: 9.285221e-07 ustep: 1 
    ## iter: 3  mgc: 2.010614e-13 
    ## outer mgc:  0.1389501 
    ## iter: 1  value: -513.5382 mgc: 0.02515968 ustep: 1 
    ## iter: 2  value: -513.5382 mgc: 9.30787e-07 ustep: 1 
    ## iter: 3  mgc: 2.171596e-13 
    ## outer mgc:  0.1390579 
    ## iter: 1  value: -513.1805 mgc: 0.005343182 ustep: 1 
    ## iter: 2  value: -513.1805 mgc: 3.903686e-08 ustep: 1 
    ## mgc: 2.171596e-13 
    ## outer mgc:  0.05608653 
    ## iter: 1  value: -513.1841 mgc: 0.005353587 ustep: 1 
    ## iter: 2  value: -513.1841 mgc: 3.91246e-08 ustep: 1 
    ## mgc: 2.293721e-13 
    ## outer mgc:  0.05596999 
    ## iter: 1  value: -513.1572 mgc: 0.02286887 ustep: 1 
    ## iter: 2  value: -513.1572 mgc: 1.275416e-06 ustep: 1 
    ## iter: 3  mgc: 2.016165e-13 
    ## outer mgc:  0.3446427 
    ## iter: 1  value: -513.2072 mgc: 0.02291505 ustep: 1 
    ## iter: 2  value: -513.2072 mgc: 1.278468e-06 ustep: 1 
    ## iter: 3  mgc: 2.258194e-13 
    ## outer mgc:  0.3452695 
    ## iter: 1  value: -513.1749 mgc: 0.002287203 ustep: 1 
    ## iter: 2  value: -513.1749 mgc: 2.067224e-08 ustep: 1 
    ## mgc: 1.700862e-13 
    ## outer mgc:  0.04229865 
    ## iter: 1  value: -513.1897 mgc: 0.002291782 ustep: 1 
    ## iter: 2  value: -513.1897 mgc: 2.074298e-08 ustep: 1 
    ## mgc: 1.829648e-13 
    ## outer mgc:  0.04237815 
    ## iter: 1  value: -513.1725 mgc: 0.0245322 ustep: 1 
    ## iter: 2  value: -513.1725 mgc: 1.615496e-06 ustep: 1 
    ## iter: 3  mgc: 1.626477e-13 
    ## outer mgc:  0.4133194 
    ## iter: 1  value: -513.1918 mgc: 0.02458132 ustep: 1 
    ## iter: 2  value: -513.1918 mgc: 1.621637e-06 ustep: 1 
    ## iter: 3  mgc: 1.948441e-13 
    ## outer mgc:  0.4148217 
    ## iter: 1  value: -513.1615 mgc: 0.006560943 ustep: 1 
    ## iter: 2  value: -513.1615 mgc: 4.113163e-06 ustep: 1 
    ## iter: 3  mgc: 2.098544e-12 
    ## outer mgc:  0.07347183 
    ## iter: 1  value: -513.2031 mgc: 0.006574078 ustep: 1 
    ## iter: 2  value: -513.2031 mgc: 4.108133e-06 ustep: 1 
    ## iter: 3  mgc: 2.031264e-12 
    ## outer mgc:  0.07404119 
    ## iter: 1  value: -513.1727 mgc: 0.009241494 ustep: 1 
    ## iter: 2  value: -513.1727 mgc: 6.450828e-08 ustep: 1 
    ## iter: 3  mgc: 2.020606e-13 
    ## outer mgc:  0.08668317 
    ## iter: 1  value: -513.1919 mgc: 0.009252625 ustep: 1 
    ## iter: 2  value: -513.1919 mgc: 6.45997e-08 ustep: 1 
    ## iter: 3  mgc: 1.838529e-13 
    ## outer mgc:  0.08701749 
    ## iter: 1  value: -513.4173 mgc: 0.02701422 ustep: 1 
    ## iter: 2  value: -513.4173 mgc: 2.422048e-06 ustep: 1 
    ## iter: 3  mgc: 2.730455e-13 
    ## outer mgc:  0.122738 
    ## iter: 1  value: -512.9473 mgc: 0.02695708 ustep: 1 
    ## iter: 2  value: -512.9473 mgc: 2.416539e-06 ustep: 1 
    ## iter: 3  mgc: 2.858165e-13 
    ## outer mgc:  0.1226899 
    ## iter: 1  value: -513.1816 mgc: 4.590618e-05 ustep: 1 
    ## iter: 2  mgc: 2.834843e-11 
    ## iter: 1  mgc: 2.834843e-11 
    ## outer mgc:  2.865548e-08 
    ## iter: 1  value: -513.1815 mgc: 0.001926392 ustep: 1 
    ## iter: 2  mgc: 2.706722e-09 
    ## outer mgc:  0.04713113 
    ## iter: 1  value: -513.1816 mgc: 0.001926392 ustep: 1 
    ## iter: 2  mgc: 2.706825e-09 
    ## outer mgc:  0.04713113 
    ## iter: 1  value: -513.182 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.182 mgc: 1.583871e-07 ustep: 1 
    ## iter: 3  mgc: 1.677547e-13 
    ## outer mgc:  0.1935738 
    ## iter: 1  value: -513.181 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.181 mgc: 1.583629e-07 ustep: 1 
    ## iter: 3  mgc: 1.667555e-13 
    ## outer mgc:  0.1935736 
    ## iter: 1  value: -513.1816 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1816 mgc: 3.342441e-07 ustep: 1 
    ## iter: 3  mgc: 1.858513e-13 
    ## outer mgc:  0.1991049 
    ## iter: 1  value: -513.1814 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1814 mgc: 3.341254e-07 ustep: 1 
    ## iter: 3  mgc: 2.120526e-13 
    ## outer mgc:  0.1991051 
    ## iter: 1  value: -513.1817 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1817 mgc: 7.189231e-07 ustep: 1 
    ## iter: 3  mgc: 1.820766e-13 
    ## outer mgc:  0.1981041 
    ## iter: 1  value: -513.1813 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1813 mgc: 7.184453e-07 ustep: 1 
    ## iter: 3  mgc: 1.8055e-13 
    ## outer mgc:  0.1981044 
    ## iter: 1  value: -513.1817 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1817 mgc: 1.058105e-06 ustep: 1 
    ## iter: 3  mgc: 1.763034e-13 
    ## outer mgc:  0.1968656 
    ## iter: 1  value: -513.1813 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1813 mgc: 1.057276e-06 ustep: 1 
    ## iter: 3  mgc: 2.068345e-13 
    ## outer mgc:  0.1968659 
    ## iter: 1  value: -513.1818 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1818 mgc: 1.440578e-06 ustep: 1 
    ## iter: 3  mgc: 2.233491e-13 
    ## outer mgc:  0.1965978 
    ## iter: 1  value: -513.1812 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1812 mgc: 1.439287e-06 ustep: 1 
    ## iter: 3  mgc: 2.020606e-13 
    ## outer mgc:  0.1965983 
    ## iter: 1  value: -513.1817 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1817 mgc: 4.713861e-07 ustep: 1 
    ## iter: 3  mgc: 1.931788e-13 
    ## outer mgc:  0.2077417 
    ## iter: 1  value: -513.1813 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1813 mgc: 4.711814e-07 ustep: 1 
    ## iter: 3  mgc: 1.96454e-13 
    ## outer mgc:  0.2077416 
    ## iter: 1  value: -513.1823 mgc: 0.00462041 ustep: 1 
    ## iter: 2  value: -513.1823 mgc: 1.917667e-06 ustep: 1 
    ## iter: 3  mgc: 1.945111e-13 
    ## outer mgc:  0.1526632 
    ## iter: 1  value: -513.1808 mgc: 0.00462041 ustep: 1 
    ## iter: 2  value: -513.1808 mgc: 1.916375e-06 ustep: 1 
    ## iter: 3  mgc: 2.029488e-13 
    ## outer mgc:  0.1526613 
    ## iter: 1  value: -513.1816 mgc: 0.00030538 ustep: 1 
    ## iter: 2  mgc: 3.625884e-09 
    ## outer mgc:  0.006529359 
    ## iter: 1  value: -513.1815 mgc: 0.00030538 ustep: 1 
    ## iter: 2  mgc: 3.625822e-09 
    ## outer mgc:  0.006529359 
    ## iter: 1  value: -513.1821 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.1821 mgc: 1.353121e-07 ustep: 1 
    ## iter: 3  mgc: 1.716405e-13 
    ## outer mgc:  0.06141303 
    ## iter: 1  value: -513.1811 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.1811 mgc: 1.353009e-07 ustep: 1 
    ## iter: 3  mgc: 2.227107e-13 
    ## outer mgc:  0.06141281 
    ## iter: 1  value: -513.1821 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.1821 mgc: 1.351001e-07 ustep: 1 
    ## iter: 3  mgc: 1.998401e-13 
    ## outer mgc:  0.06393398 
    ## iter: 1  value: -513.181 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.181 mgc: 1.350824e-07 ustep: 1 
    ## iter: 3  mgc: 1.79079e-13 
    ## outer mgc:  0.0639338 
    ## iter: 1  value: -513.1821 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.1821 mgc: 1.202875e-07 ustep: 1 
    ## iter: 3  mgc: 1.758593e-13 
    ## outer mgc:  0.06475325 
    ## iter: 1  value: -513.181 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.181 mgc: 1.202684e-07 ustep: 1 
    ## iter: 3  mgc: 2.327999e-13 
    ## outer mgc:  0.06475312 
    ## iter: 1  value: -513.1821 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.1821 mgc: 1.354904e-07 ustep: 1 
    ## iter: 3  mgc: 2.517986e-13 
    ## outer mgc:  0.06512819 
    ## iter: 1  value: -513.181 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.181 mgc: 1.354578e-07 ustep: 1 
    ## iter: 3  mgc: 2.04281e-13 
    ## outer mgc:  0.06512808 
    ## iter: 1  value: -513.1821 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.1821 mgc: 1.687313e-07 ustep: 1 
    ## iter: 3  mgc: 2.074174e-13 
    ## outer mgc:  0.06534838 
    ## iter: 1  value: -513.181 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.181 mgc: 1.686918e-07 ustep: 1 
    ## iter: 3  mgc: 1.714184e-13 
    ## outer mgc:  0.06534828 
    ## iter: 1  value: -513.1821 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.1821 mgc: 2.261753e-07 ustep: 1 
    ## iter: 3  mgc: 1.993961e-13 
    ## outer mgc:  0.06506935 
    ## iter: 1  value: -513.181 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.181 mgc: 2.26113e-07 ustep: 1 
    ## iter: 3  mgc: 1.775247e-13 
    ## outer mgc:  0.06506915 
    ## iter: 1  value: -513.1827 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.1827 mgc: 1.47852e-06 ustep: 1 
    ## iter: 3  mgc: 2.122746e-13 
    ## outer mgc:  0.1153 
    ## iter: 1  value: -513.1804 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.1804 mgc: 1.477846e-06 ustep: 1 
    ## iter: 3  mgc: 1.896261e-13 
    ## outer mgc:  0.1152961 
    ## iter: 1  value: -512.9412 mgc: 0.05536814 ustep: 1 
    ## iter: 2  value: -512.9412 mgc: 5.157997e-06 ustep: 1 
    ## iter: 3  mgc: 6.134347e-13 
    ## outer mgc:  0.2146452 
    ## iter: 1  value: -513.4218 mgc: 0.0555161 ustep: 1 
    ## iter: 2  value: -513.4218 mgc: 5.151564e-06 ustep: 1 
    ## iter: 3  mgc: 6.08508e-13 
    ## outer mgc:  0.2146216 
    ## iter: 1  value: -513.1611 mgc: 0.0404238 ustep: 1 
    ## iter: 2  value: -513.1611 mgc: 7.855219e-07 ustep: 1 
    ## iter: 3  mgc: 1.949552e-13 
    ## outer mgc:  0.09272241 
    ## iter: 1  value: -513.202 mgc: 0.04046424 ustep: 1 
    ## iter: 2  value: -513.202 mgc: 7.869563e-07 ustep: 1 
    ## iter: 3  mgc: 1.727507e-13 
    ## outer mgc:  0.09273996 
    ## iter: 1  value: -513.1705 mgc: 0.009328382 ustep: 1 
    ## iter: 2  value: -513.1705 mgc: 4.66865e-08 ustep: 1 
    ## iter: 3  mgc: 2.460254e-13 
    ## outer mgc:  0.08404574 
    ## iter: 1  value: -513.1927 mgc: 0.009347057 ustep: 1 
    ## iter: 2  value: -513.1927 mgc: 4.682226e-08 ustep: 1 
    ## iter: 3  mgc: 1.638689e-13 
    ## outer mgc:  0.08409916 
    ## iter: 1  value: -512.766 mgc: 0.03541207 ustep: 1 
    ## iter: 2  value: -512.766 mgc: 2.517494e-06 ustep: 1 
    ## iter: 3  mgc: 8.109069e-13 
    ## outer mgc:  0.118983 
    ## iter: 1  value: -513.5972 mgc: 0.03548296 ustep: 1 
    ## iter: 2  value: -513.5972 mgc: 2.521578e-06 ustep: 1 
    ## iter: 3  mgc: 8.402168e-13 
    ## outer mgc:  0.1188253 
    ## iter: 1  value: -512.8257 mgc: 0.02510938 ustep: 1 
    ## iter: 2  value: -512.8257 mgc: 9.285219e-07 ustep: 1 
    ## iter: 3  mgc: 1.949552e-13 
    ## outer mgc:  0.1391081 
    ## iter: 1  value: -513.5375 mgc: 0.02515965 ustep: 1 
    ## iter: 2  value: -513.5375 mgc: 9.307869e-07 ustep: 1 
    ## iter: 3  mgc: 2.076117e-13 
    ## outer mgc:  0.1388997 
    ## iter: 1  value: -513.1798 mgc: 0.005343195 ustep: 1 
    ## iter: 2  value: -513.1798 mgc: 3.903716e-08 ustep: 1 
    ## mgc: 1.79412e-13 
    ## outer mgc:  0.05598128 
    ## iter: 1  value: -513.1834 mgc: 0.0053536 ustep: 1 
    ## iter: 2  value: -513.1834 mgc: 3.912486e-08 ustep: 1 
    ## mgc: 1.623424e-13 
    ## outer mgc:  0.05607556 
    ## iter: 1  value: -513.1564 mgc: 0.02286884 ustep: 1 
    ## iter: 2  value: -513.1564 mgc: 1.275412e-06 ustep: 1 
    ## iter: 3  mgc: 2.060574e-13 
    ## outer mgc:  0.3447605 
    ## iter: 1  value: -513.2065 mgc: 0.02291502 ustep: 1 
    ## iter: 2  value: -513.2065 mgc: 1.278464e-06 ustep: 1 
    ## iter: 3  mgc: 2.247091e-13 
    ## outer mgc:  0.3451511 
    ## iter: 1  value: -513.1742 mgc: 0.002287244 ustep: 1 
    ## iter: 2  value: -513.1742 mgc: 2.067405e-08 ustep: 1 
    ## mgc: 1.909584e-13 
    ## outer mgc:  0.04229913 
    ## iter: 1  value: -513.189 mgc: 0.002291823 ustep: 1 
    ## iter: 2  value: -513.189 mgc: 2.074483e-08 ustep: 1 
    ## mgc: 1.783018e-13 
    ## outer mgc:  0.04237758 
    ## iter: 1  value: -513.1718 mgc: 0.02453216 ustep: 1 
    ## iter: 2  value: -513.1718 mgc: 1.615496e-06 ustep: 1 
    ## iter: 3  mgc: 2.352563e-13 
    ## outer mgc:  0.4137418 
    ## iter: 1  value: -513.191 mgc: 0.02458128 ustep: 1 
    ## iter: 2  value: -513.191 mgc: 1.621636e-06 ustep: 1 
    ## iter: 3  mgc: 1.630918e-13 
    ## outer mgc:  0.4143977 
    ## iter: 1  value: -513.1607 mgc: 0.006560904 ustep: 1 
    ## iter: 2  value: -513.1607 mgc: 4.113129e-06 ustep: 1 
    ## iter: 3  mgc: 2.075451e-12 
    ## outer mgc:  0.0737072 
    ## iter: 1  value: -513.2024 mgc: 0.006574039 ustep: 1 
    ## iter: 2  value: -513.2024 mgc: 4.108099e-06 ustep: 1 
    ## iter: 3  mgc: 2.097655e-12 
    ## outer mgc:  0.07380516 
    ## iter: 1  value: -513.172 mgc: 0.009241497 ustep: 1 
    ## iter: 2  value: -513.172 mgc: 6.45085e-08 ustep: 1 
    ## iter: 3  mgc: 1.820766e-13 
    ## outer mgc:  0.0868015 
    ## iter: 1  value: -513.1912 mgc: 0.009252628 ustep: 1 
    ## iter: 2  value: -513.1912 mgc: 6.459996e-08 ustep: 1 
    ## iter: 3  mgc: 2.096101e-13 
    ## outer mgc:  0.08689954 
    ## iter: 1  value: -513.4166 mgc: 0.02701421 ustep: 1 
    ## iter: 2  value: -513.4166 mgc: 2.422037e-06 ustep: 1 
    ## iter: 3  mgc: 2.429532e-13 
    ## outer mgc:  0.1226965 
    ## iter: 1  value: -512.9466 mgc: 0.02695707 ustep: 1 
    ## iter: 2  value: -512.9466 mgc: 2.416528e-06 ustep: 1 
    ## iter: 3  mgc: 2.500222e-13 
    ## outer mgc:  0.1227309 
    ## iter: 1  mgc: 1.716454e-09 
    ## iter: 1  mgc: 1.716454e-09 
    ## outer mgc:  4.56358e-11 
    ## iter: 1  value: -513.1815 mgc: 0.001926393 ustep: 1 
    ## iter: 2  mgc: 2.706689e-09 
    ## outer mgc:  0.04713113 
    ## iter: 1  value: -513.1816 mgc: 0.001926393 ustep: 1 
    ## iter: 2  mgc: 2.706689e-09 
    ## outer mgc:  0.04713113 
    ## iter: 1  value: -513.182 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.182 mgc: 1.583871e-07 ustep: 1 
    ## iter: 3  mgc: 1.766087e-13 
    ## outer mgc:  0.1935738 
    ## iter: 1  value: -513.181 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.181 mgc: 1.583629e-07 ustep: 1 
    ## iter: 3  mgc: 1.747491e-13 
    ## outer mgc:  0.1935736 
    ## iter: 1  value: -513.1816 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1816 mgc: 3.342441e-07 ustep: 1 
    ## iter: 3  mgc: 1.707523e-13 
    ## outer mgc:  0.1991049 
    ## iter: 1  value: -513.1814 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1814 mgc: 3.341253e-07 ustep: 1 
    ## iter: 3  mgc: 1.969536e-13 
    ## outer mgc:  0.1991051 
    ## iter: 1  value: -513.1817 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1817 mgc: 7.189232e-07 ustep: 1 
    ## iter: 3  mgc: 2.082778e-13 
    ## outer mgc:  0.1981041 
    ## iter: 1  value: -513.1813 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1813 mgc: 7.184452e-07 ustep: 1 
    ## iter: 3  mgc: 1.84297e-13 
    ## outer mgc:  0.1981044 
    ## iter: 1  value: -513.1817 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1817 mgc: 1.058105e-06 ustep: 1 
    ## iter: 3  mgc: 1.856293e-13 
    ## outer mgc:  0.1968656 
    ## iter: 1  value: -513.1813 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1813 mgc: 1.057276e-06 ustep: 1 
    ## iter: 3  mgc: 1.956213e-13 
    ## outer mgc:  0.1968659 
    ## iter: 1  value: -513.1818 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1818 mgc: 1.440579e-06 ustep: 1 
    ## iter: 3  mgc: 1.824096e-13 
    ## outer mgc:  0.1965978 
    ## iter: 1  value: -513.1812 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1812 mgc: 1.439287e-06 ustep: 1 
    ## iter: 3  mgc: 1.918465e-13 
    ## outer mgc:  0.1965983 
    ## iter: 1  value: -513.1817 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1817 mgc: 4.713862e-07 ustep: 1 
    ## iter: 3  mgc: 1.659783e-13 
    ## outer mgc:  0.2077417 
    ## iter: 1  value: -513.1813 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1813 mgc: 4.711813e-07 ustep: 1 
    ## iter: 3  mgc: 1.925127e-13 
    ## outer mgc:  0.2077416 
    ## iter: 1  value: -513.1823 mgc: 0.00462041 ustep: 1 
    ## iter: 2  value: -513.1823 mgc: 1.917668e-06 ustep: 1 
    ## iter: 3  mgc: 1.785239e-13 
    ## outer mgc:  0.1526632 
    ## iter: 1  value: -513.1808 mgc: 0.00462041 ustep: 1 
    ## iter: 2  value: -513.1808 mgc: 1.916375e-06 ustep: 1 
    ## iter: 3  mgc: 1.738609e-13 
    ## outer mgc:  0.1526613 
    ## iter: 1  value: -513.1816 mgc: 0.0003053817 ustep: 1 
    ## iter: 2  mgc: 3.625877e-09 
    ## outer mgc:  0.006529359 
    ## iter: 1  value: -513.1815 mgc: 0.000305381 ustep: 1 
    ## iter: 2  mgc: 3.625773e-09 
    ## outer mgc:  0.006529359 
    ## iter: 1  value: -513.1821 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.1821 mgc: 1.353122e-07 ustep: 1 
    ## iter: 3  mgc: 1.671996e-13 
    ## outer mgc:  0.06141303 
    ## iter: 1  value: -513.1811 mgc: 0.00236829 ustep: 1 
    ## iter: 2  value: -513.1811 mgc: 1.353008e-07 ustep: 1 
    ## iter: 3  mgc: 2.14273e-13 
    ## outer mgc:  0.06141281 
    ## iter: 1  value: -513.1821 mgc: 0.00236829 ustep: 1 
    ## iter: 2  value: -513.1821 mgc: 1.351002e-07 ustep: 1 
    ## iter: 3  mgc: 2.344791e-13 
    ## outer mgc:  0.06393398 
    ## iter: 1  value: -513.181 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.181 mgc: 1.350824e-07 ustep: 1 
    ## iter: 3  mgc: 2.160494e-13 
    ## outer mgc:  0.0639338 
    ## iter: 1  value: -513.1821 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.1821 mgc: 1.202875e-07 ustep: 1 
    ## iter: 3  mgc: 1.905143e-13 
    ## outer mgc:  0.06475325 
    ## iter: 1  value: -513.181 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.181 mgc: 1.202682e-07 ustep: 1 
    ## iter: 3  mgc: 1.949552e-13 
    ## outer mgc:  0.06475312 
    ## iter: 1  value: -513.1821 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.1821 mgc: 1.354904e-07 ustep: 1 
    ## iter: 3  mgc: 1.674216e-13 
    ## outer mgc:  0.06512819 
    ## iter: 1  value: -513.181 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.181 mgc: 1.354578e-07 ustep: 1 
    ## iter: 3  mgc: 1.786349e-13 
    ## outer mgc:  0.06512808 
    ## iter: 1  value: -513.1821 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.1821 mgc: 1.687314e-07 ustep: 1 
    ## iter: 3  mgc: 1.638689e-13 
    ## outer mgc:  0.06534838 
    ## iter: 1  value: -513.181 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.181 mgc: 1.686917e-07 ustep: 1 
    ## iter: 3  mgc: 1.891265e-13 
    ## outer mgc:  0.06534828 
    ## iter: 1  value: -513.1821 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.1821 mgc: 2.261753e-07 ustep: 1 
    ## iter: 3  mgc: 1.74305e-13 
    ## outer mgc:  0.06506935 
    ## iter: 1  value: -513.181 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.181 mgc: 2.26113e-07 ustep: 1 
    ## iter: 3  mgc: 2.065015e-13 
    ## outer mgc:  0.06506915 
    ## iter: 1  value: -513.1827 mgc: 0.00236829 ustep: 1 
    ## iter: 2  value: -513.1827 mgc: 1.47852e-06 ustep: 1 
    ## iter: 3  mgc: 1.696421e-13 
    ## outer mgc:  0.1153 
    ## iter: 1  value: -513.1804 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.1804 mgc: 1.477846e-06 ustep: 1 
    ## iter: 3  mgc: 1.763277e-13 
    ## outer mgc:  0.1152961 
    ## iter: 1  value: -512.9412 mgc: 0.05536814 ustep: 1 
    ## iter: 2  value: -512.9412 mgc: 5.157997e-06 ustep: 1 
    ## iter: 3  mgc: 6.324767e-13 
    ## outer mgc:  0.2146452 
    ## iter: 1  value: -513.4218 mgc: 0.0555161 ustep: 1 
    ## iter: 2  value: -513.4218 mgc: 5.151564e-06 ustep: 1 
    ## iter: 3  mgc: 5.981604e-13 
    ## outer mgc:  0.2146216 
    ## iter: 1  value: -513.1611 mgc: 0.0404238 ustep: 1 
    ## iter: 2  value: -513.1611 mgc: 7.85522e-07 ustep: 1 
    ## iter: 3  mgc: 1.971756e-13 
    ## outer mgc:  0.09272241 
    ## iter: 1  value: -513.202 mgc: 0.04046424 ustep: 1 
    ## iter: 2  value: -513.202 mgc: 7.869564e-07 ustep: 1 
    ## iter: 3  mgc: 1.745271e-13 
    ## outer mgc:  0.09273996 
    ## iter: 1  value: -513.1705 mgc: 0.009328381 ustep: 1 
    ## iter: 2  value: -513.1705 mgc: 4.668647e-08 ustep: 1 
    ## iter: 3  mgc: 1.920825e-13 
    ## outer mgc:  0.08404574 
    ## iter: 1  value: -513.1927 mgc: 0.009347057 ustep: 1 
    ## iter: 2  value: -513.1927 mgc: 4.682224e-08 ustep: 1 
    ## iter: 3  mgc: 1.736909e-13 
    ## outer mgc:  0.08409916 
    ## iter: 1  value: -512.766 mgc: 0.03541207 ustep: 1 
    ## iter: 2  value: -512.766 mgc: 2.517494e-06 ustep: 1 
    ## iter: 3  mgc: 8.65974e-13 
    ## outer mgc:  0.118983 
    ## iter: 1  value: -513.5972 mgc: 0.03548296 ustep: 1 
    ## iter: 2  value: -513.5972 mgc: 2.521578e-06 ustep: 1 
    ## iter: 3  mgc: 8.730794e-13 
    ## outer mgc:  0.1188253 
    ## iter: 1  value: -512.8257 mgc: 0.02510938 ustep: 1 
    ## iter: 2  value: -512.8257 mgc: 9.285219e-07 ustep: 1 
    ## iter: 3  mgc: 1.638689e-13 
    ## outer mgc:  0.1391081 
    ## iter: 1  value: -513.5375 mgc: 0.02515965 ustep: 1 
    ## iter: 2  value: -513.5375 mgc: 9.307869e-07 ustep: 1 
    ## iter: 3  mgc: 2.060574e-13 
    ## outer mgc:  0.1388997 
    ## iter: 1  value: -513.1798 mgc: 0.005343195 ustep: 1 
    ## iter: 2  value: -513.1798 mgc: 3.903718e-08 ustep: 1 
    ## mgc: 1.483258e-13 
    ## outer mgc:  0.05598128 
    ## iter: 1  value: -513.1834 mgc: 0.0053536 ustep: 1 
    ## iter: 2  value: -513.1834 mgc: 3.912488e-08 ustep: 1 
    ## mgc: 1.816325e-13 
    ## outer mgc:  0.05607556 
    ## iter: 1  value: -513.1564 mgc: 0.02286884 ustep: 1 
    ## iter: 2  value: -513.1564 mgc: 1.275412e-06 ustep: 1 
    ## iter: 3  mgc: 1.960654e-13 
    ## outer mgc:  0.3447605 
    ## iter: 1  value: -513.2065 mgc: 0.02291502 ustep: 1 
    ## iter: 2  value: -513.2065 mgc: 1.278464e-06 ustep: 1 
    ## iter: 3  mgc: 2.278178e-13 
    ## outer mgc:  0.3451511 
    ## iter: 1  value: -513.1742 mgc: 0.002287246 ustep: 1 
    ## iter: 2  value: -513.1742 mgc: 2.067405e-08 ustep: 1 
    ## mgc: 1.758593e-13 
    ## outer mgc:  0.04229916 
    ## iter: 1  value: -513.189 mgc: 0.002291822 ustep: 1 
    ## iter: 2  value: -513.189 mgc: 2.07448e-08 ustep: 1 
    ## mgc: 1.633138e-13 
    ## outer mgc:  0.04237755 
    ## iter: 1  value: -513.1718 mgc: 0.02453216 ustep: 1 
    ## iter: 2  value: -513.1718 mgc: 1.615496e-06 ustep: 1 
    ## iter: 3  mgc: 1.890155e-13 
    ## outer mgc:  0.4137418 
    ## iter: 1  value: -513.191 mgc: 0.02458128 ustep: 1 
    ## iter: 2  value: -513.191 mgc: 1.621636e-06 ustep: 1 
    ## iter: 3  mgc: 2.207123e-13 
    ## outer mgc:  0.4143977 
    ## iter: 1  value: -513.1607 mgc: 0.006560904 ustep: 1 
    ## iter: 2  value: -513.1607 mgc: 4.113129e-06 ustep: 1 
    ## iter: 3  mgc: 2.09055e-12 
    ## outer mgc:  0.0737072 
    ## iter: 1  value: -513.2024 mgc: 0.006574039 ustep: 1 
    ## iter: 2  value: -513.2024 mgc: 4.108099e-06 ustep: 1 
    ## iter: 3  mgc: 2.077671e-12 
    ## outer mgc:  0.07380516 
    ## iter: 1  value: -513.172 mgc: 0.009241498 ustep: 1 
    ## iter: 2  value: -513.172 mgc: 6.450848e-08 ustep: 1 
    ## iter: 3  mgc: 1.756373e-13 
    ## outer mgc:  0.0868015 
    ## iter: 1  value: -513.1912 mgc: 0.009252628 ustep: 1 
    ## iter: 2  value: -513.1912 mgc: 6.460001e-08 ustep: 1 
    ## iter: 3  mgc: 1.767475e-13 
    ## outer mgc:  0.08689954 
    ## iter: 1  value: -513.4166 mgc: 0.02701421 ustep: 1 
    ## iter: 2  value: -513.4166 mgc: 2.422037e-06 ustep: 1 
    ## iter: 3  mgc: 2.572526e-13 
    ## outer mgc:  0.1226965 
    ## iter: 1  value: -512.9466 mgc: 0.02695707 ustep: 1 
    ## iter: 2  value: -512.9466 mgc: 2.416528e-06 ustep: 1 
    ## iter: 3  mgc: 2.69007e-13 
    ## outer mgc:  0.1227309 
    ## iter: 1  mgc: 1.718285e-09 
    ## iter: 1  value: -513.1815 mgc: 0.001926393 ustep: 1 
    ## iter: 2  mgc: 2.706773e-09 
    ## outer mgc:  0.04713113 
    ## iter: 1  value: -513.1816 mgc: 0.001926393 ustep: 1 
    ## iter: 2  mgc: 2.706735e-09 
    ## outer mgc:  0.04713113 
    ## iter: 1  value: -513.182 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.182 mgc: 1.583871e-07 ustep: 1 
    ## iter: 3  mgc: 2.016165e-13 
    ## outer mgc:  0.1935738 
    ## iter: 1  value: -513.181 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.181 mgc: 1.583629e-07 ustep: 1 
    ## iter: 3  mgc: 2.025047e-13 
    ## outer mgc:  0.1935736 
    ## iter: 1  value: -513.1816 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1816 mgc: 3.342441e-07 ustep: 1 
    ## iter: 3  mgc: 1.905143e-13 
    ## outer mgc:  0.1991049 
    ## iter: 1  value: -513.1814 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1814 mgc: 3.341253e-07 ustep: 1 
    ## iter: 3  mgc: 1.746381e-13 
    ## outer mgc:  0.1991051 
    ## iter: 1  value: -513.1817 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1817 mgc: 7.189232e-07 ustep: 1 
    ## iter: 3  mgc: 1.896816e-13 
    ## outer mgc:  0.1981041 
    ## iter: 1  value: -513.1813 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1813 mgc: 7.184451e-07 ustep: 1 
    ## iter: 3  mgc: 1.763034e-13 
    ## outer mgc:  0.1981044 
    ## iter: 1  value: -513.1817 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1817 mgc: 1.058105e-06 ustep: 1 
    ## iter: 3  mgc: 2.031708e-13 
    ## outer mgc:  0.1968656 
    ## iter: 1  value: -513.1813 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1813 mgc: 1.057276e-06 ustep: 1 
    ## iter: 3  mgc: 1.860734e-13 
    ## outer mgc:  0.1968659 
    ## iter: 1  value: -513.1818 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1818 mgc: 1.440579e-06 ustep: 1 
    ## iter: 3  mgc: 1.816325e-13 
    ## outer mgc:  0.1965978 
    ## iter: 1  value: -513.1812 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1812 mgc: 1.439287e-06 ustep: 1 
    ## iter: 3  mgc: 1.527667e-13 
    ## outer mgc:  0.1965983 
    ## iter: 1  value: -513.1817 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1817 mgc: 4.713862e-07 ustep: 1 
    ## iter: 3  mgc: 1.754152e-13 
    ## outer mgc:  0.2077417 
    ## iter: 1  value: -513.1813 mgc: 0.008420338 ustep: 1 
    ## iter: 2  value: -513.1813 mgc: 4.711813e-07 ustep: 1 
    ## iter: 3  mgc: 2.020606e-13 
    ## outer mgc:  0.2077416 
    ## iter: 1  value: -513.1823 mgc: 0.00462041 ustep: 1 
    ## iter: 2  value: -513.1823 mgc: 1.917668e-06 ustep: 1 
    ## iter: 3  mgc: 1.718625e-13 
    ## outer mgc:  0.1526632 
    ## iter: 1  value: -513.1808 mgc: 0.00462041 ustep: 1 
    ## iter: 2  value: -513.1808 mgc: 1.916375e-06 ustep: 1 
    ## iter: 3  mgc: 1.656453e-13 
    ## outer mgc:  0.1526613 
    ## iter: 1  value: -513.1816 mgc: 0.0003053817 ustep: 1 
    ## iter: 2  mgc: 3.625884e-09 
    ## outer mgc:  0.006529359 
    ## iter: 1  value: -513.1815 mgc: 0.000305381 ustep: 1 
    ## iter: 2  mgc: 3.625781e-09 
    ## outer mgc:  0.006529359 
    ## iter: 1  value: -513.1821 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.1821 mgc: 1.353121e-07 ustep: 1 
    ## iter: 3  mgc: 2.038369e-13 
    ## outer mgc:  0.06141303 
    ## iter: 1  value: -513.1811 mgc: 0.00236829 ustep: 1 
    ## iter: 2  value: -513.1811 mgc: 1.353008e-07 ustep: 1 
    ## iter: 3  mgc: 1.616485e-13 
    ## outer mgc:  0.06141281 
    ## iter: 1  value: -513.1821 mgc: 0.00236829 ustep: 1 
    ## iter: 2  value: -513.1821 mgc: 1.351001e-07 ustep: 1 
    ## iter: 3  mgc: 1.909584e-13 
    ## outer mgc:  0.06393398 
    ## iter: 1  value: -513.181 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.181 mgc: 1.350823e-07 ustep: 1 
    ## iter: 3  mgc: 1.705303e-13 
    ## outer mgc:  0.0639338 
    ## iter: 1  value: -513.1821 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.1821 mgc: 1.202874e-07 ustep: 1 
    ## iter: 3  mgc: 2.053357e-13 
    ## outer mgc:  0.06475325 
    ## iter: 1  value: -513.181 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.181 mgc: 1.202683e-07 ustep: 1 
    ## iter: 3  mgc: 1.939837e-13 
    ## outer mgc:  0.06475312 
    ## iter: 1  value: -513.1821 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.1821 mgc: 1.354904e-07 ustep: 1 
    ## iter: 3  mgc: 1.896261e-13 
    ## outer mgc:  0.06512819 
    ## iter: 1  value: -513.181 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.181 mgc: 1.354578e-07 ustep: 1 
    ## iter: 3  mgc: 1.820766e-13 
    ## outer mgc:  0.06512808 
    ## iter: 1  value: -513.1821 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.1821 mgc: 1.687314e-07 ustep: 1 
    ## iter: 3  mgc: 2.051692e-13 
    ## outer mgc:  0.06534838 
    ## iter: 1  value: -513.181 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.181 mgc: 1.686917e-07 ustep: 1 
    ## iter: 3  mgc: 1.971756e-13 
    ## outer mgc:  0.06534828 
    ## iter: 1  value: -513.1821 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.1821 mgc: 2.261753e-07 ustep: 1 
    ## iter: 3  mgc: 1.885159e-13 
    ## outer mgc:  0.06506935 
    ## iter: 1  value: -513.181 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.181 mgc: 2.26113e-07 ustep: 1 
    ## iter: 3  mgc: 1.638689e-13 
    ## outer mgc:  0.06506915 
    ## iter: 1  value: -513.1827 mgc: 0.00236829 ustep: 1 
    ## iter: 2  value: -513.1827 mgc: 1.47852e-06 ustep: 1 
    ## iter: 3  mgc: 2.179368e-13 
    ## outer mgc:  0.1153 
    ## iter: 1  value: -513.1804 mgc: 0.002368289 ustep: 1 
    ## iter: 2  value: -513.1804 mgc: 1.477846e-06 ustep: 1 
    ## iter: 3  mgc: 1.907363e-13 
    ## outer mgc:  0.1152961 
    ## iter: 1  value: -512.9412 mgc: 0.05536814 ustep: 1 
    ## iter: 2  value: -512.9412 mgc: 5.157997e-06 ustep: 1 
    ## iter: 3  mgc: 5.855039e-13 
    ## outer mgc:  0.2146452 
    ## iter: 1  value: -513.4218 mgc: 0.0555161 ustep: 1 
    ## iter: 2  value: -513.4218 mgc: 5.151564e-06 ustep: 1 
    ## iter: 3  mgc: 6.294323e-13 
    ## outer mgc:  0.2146216 
    ## iter: 1  value: -513.1611 mgc: 0.0404238 ustep: 1 
    ## iter: 2  value: -513.1611 mgc: 7.85522e-07 ustep: 1 
    ## iter: 3  mgc: 1.681988e-13 
    ## outer mgc:  0.09272241 
    ## iter: 1  value: -513.202 mgc: 0.04046424 ustep: 1 
    ## iter: 2  value: -513.202 mgc: 7.869563e-07 ustep: 1 
    ## iter: 3  mgc: 1.866285e-13 
    ## outer mgc:  0.09273996 
    ## iter: 1  value: -513.1705 mgc: 0.009328381 ustep: 1 
    ## iter: 2  value: -513.1705 mgc: 4.668651e-08 ustep: 1 
    ## iter: 3  mgc: 2.120526e-13 
    ## outer mgc:  0.08404574 
    ## iter: 1  value: -513.1927 mgc: 0.009347057 ustep: 1 
    ## iter: 2  value: -513.1927 mgc: 4.682232e-08 ustep: 1 
    ## iter: 3  mgc: 1.897371e-13 
    ## outer mgc:  0.08409916 
    ## iter: 1  value: -512.766 mgc: 0.03541207 ustep: 1 
    ## iter: 2  value: -512.766 mgc: 2.517494e-06 ustep: 1 
    ## iter: 3  mgc: 8.242296e-13 
    ## outer mgc:  0.118983 
    ## iter: 1  value: -513.5972 mgc: 0.03548296 ustep: 1 
    ## iter: 2  value: -513.5972 mgc: 2.521578e-06 ustep: 1 
    ## iter: 3  mgc: 8.588685e-13 
    ## outer mgc:  0.1188253 
    ## iter: 1  value: -512.8257 mgc: 0.02510938 ustep: 1 
    ## iter: 2  value: -512.8257 mgc: 9.28522e-07 ustep: 1 
    ## iter: 3  mgc: 1.98952e-13 
    ## outer mgc:  0.1391081 
    ## iter: 1  value: -513.5375 mgc: 0.02515965 ustep: 1 
    ## iter: 2  value: -513.5375 mgc: 9.307869e-07 ustep: 1 
    ## iter: 3  mgc: 1.837142e-13 
    ## outer mgc:  0.1388997 
    ## iter: 1  value: -513.1798 mgc: 0.005343195 ustep: 1 
    ## iter: 2  value: -513.1798 mgc: 3.903719e-08 ustep: 1 
    ## mgc: 1.64313e-13 
    ## outer mgc:  0.05598128 
    ## iter: 1  value: -513.1834 mgc: 0.0053536 ustep: 1 
    ## iter: 2  value: -513.1834 mgc: 3.912486e-08 ustep: 1 
    ## mgc: 1.962874e-13 
    ## outer mgc:  0.05607556 
    ## iter: 1  value: -513.1564 mgc: 0.02286884 ustep: 1 
    ## iter: 2  value: -513.1564 mgc: 1.275412e-06 ustep: 1 
    ## iter: 3  mgc: 2.231548e-13 
    ## outer mgc:  0.3447605 
    ## iter: 1  value: -513.2065 mgc: 0.02291502 ustep: 1 
    ## iter: 2  value: -513.2065 mgc: 1.278464e-06 ustep: 1 
    ## iter: 3  mgc: 2.007283e-13 
    ## outer mgc:  0.3451511 
    ## iter: 1  value: -513.1742 mgc: 0.002287246 ustep: 1 
    ## iter: 2  value: -513.1742 mgc: 2.067406e-08 ustep: 1 
    ## mgc: 1.882938e-13 
    ## outer mgc:  0.04229916 
    ## iter: 1  value: -513.189 mgc: 0.002291822 ustep: 1 
    ## iter: 2  value: -513.189 mgc: 2.074482e-08 ustep: 1 
    ## mgc: 1.836309e-13 
    ## outer mgc:  0.04237755 
    ## iter: 1  value: -513.1718 mgc: 0.02453216 ustep: 1 
    ## iter: 2  value: -513.1718 mgc: 1.615496e-06 ustep: 1 
    ## iter: 3  mgc: 2.072786e-13 
    ## outer mgc:  0.4137418 
    ## iter: 1  value: -513.191 mgc: 0.02458128 ustep: 1 
    ## iter: 2  value: -513.191 mgc: 1.621636e-06 ustep: 1 
    ## iter: 3  mgc: 1.778577e-13 
    ## outer mgc:  0.4143977 
    ## iter: 1  value: -513.1607 mgc: 0.006560904 ustep: 1 
    ## iter: 2  value: -513.1607 mgc: 4.113129e-06 ustep: 1 
    ## iter: 3  mgc: 2.106981e-12 
    ## outer mgc:  0.0737072 
    ## iter: 1  value: -513.2024 mgc: 0.006574039 ustep: 1 
    ## iter: 2  value: -513.2024 mgc: 4.108099e-06 ustep: 1 
    ## iter: 3  mgc: 2.120304e-12 
    ## outer mgc:  0.07380516 
    ## iter: 1  value: -513.172 mgc: 0.009241498 ustep: 1 
    ## iter: 2  value: -513.172 mgc: 6.450848e-08 ustep: 1 
    ## iter: 3  mgc: 1.929013e-13 
    ## outer mgc:  0.0868015 
    ## iter: 1  value: -513.1912 mgc: 0.009252628 ustep: 1 
    ## iter: 2  value: -513.1912 mgc: 6.459999e-08 ustep: 1 
    ## iter: 3  mgc: 1.909653e-13 
    ## outer mgc:  0.08689954 
    ## iter: 1  value: -513.4166 mgc: 0.02701421 ustep: 1 
    ## iter: 2  value: -513.4166 mgc: 2.422037e-06 ustep: 1 
    ## iter: 3  mgc: 2.991635e-13 
    ## outer mgc:  0.1226965 
    ## iter: 1  value: -512.9466 mgc: 0.02695707 ustep: 1 
    ## iter: 2  value: -512.9466 mgc: 2.416528e-06 ustep: 1 
    ## iter: 3  mgc: 2.954859e-13 
    ## outer mgc:  0.1227309 
    ## iter: 1  mgc: 1.718285e-09 
    ## outer mgc:  1.081385e-12 
    ## outer mgc:  1

    ## [12:49:00]   model.R done

your project should now look like this:

``` r
                           
 example-4                 
  ¦--bootstrap             
  ¦   ¦--data              
  ¦   ¦   ¦--sam_config    
  ¦   ¦   ¦   °--model.cfg 
  ¦   ¦   °--sam_data      
  ¦   ¦       ¦--cn.dat    
  ¦   ¦       ¦--cw.dat    
  ¦   ¦       ¦--dw.dat    
  ¦   ¦       ¦--lf.dat    
  ¦   ¦       ¦--lw.dat    
  ¦   ¦       ¦--mo.dat    
  ¦   ¦       ¦--nm.dat    
  ¦   ¦       ¦--pf.dat    
  ¦   ¦       ¦--pm.dat    
  ¦   ¦       ¦--survey.dat
  ¦   ¦       °--sw.dat    
  ¦   ¦--DATA.bib          
  ¦   ¦--initial           
  ¦   ¦   °--data          
  ¦   ¦--sam_config.R      
  ¦   °--sam_data.R        
  ¦--data                  
  ¦   ¦--catage.csv        
  ¦   ¦--data.RData        
  ¦   ¦--datage.csv        
  ¦   ¦--landfrac.csv      
  ¦   ¦--latage.csv        
  ¦   ¦--maturity.csv      
  ¦   ¦--natmort.csv       
  ¦   ¦--propf.csv         
  ¦   ¦--propm.csv         
  ¦   ¦--wcatch.csv        
  ¦   ¦--wdiscards.csv     
  ¦   ¦--wlandings.csv     
  ¦   °--wstock.csv        
  ¦--data.R                
  ¦--model                 
  ¦   ¦--fit.RData         
  ¦   °--retro_fit.RData   
  ¦--model.R               
  ¦--output.R              
  °--report.R              
```

## Writing TAF tables

In the output section we take the model and any aditional analyses and
create human readable, but full precision, outputs. This is much like
the data section, but we are dealing with model outputs.

``` r
## Extract results of interest, write TAF output tables

## Before:
## After: csv tables of assessment output

library(icesTAF)
library(stockassessment)

mkdir("output")

# load fit
load("model/fit.rData", verbose = TRUE)

# Model Parameters
partab <- partable(fit)

# Fs
fatage <- faytable(fit)
fatage <- fatage[, -1]
fatage <- as.data.frame(fatage)

# Ns
natage <- as.data.frame(ntable(fit))

# Catch
catab <- as.data.frame(catchtable(fit))
colnames(catab) <- c("Catch", "Low", "High")

# TSB
tsb <- as.data.frame(tsbtable(fit))
colnames(tsb) <- c("TSB", "Low", "High")

# Summary Table
tab.summary <- cbind(as.data.frame(summary(fit)), tsb)
tab.summary <- cbind(tab.summary, catab)
# should probably make Low and High column names unique R_Low etc.

mohns_rho <- mohn(retro_fit)
mohns_rho <- as.data.frame(t(mohns_rho))

## Write tables to output directory
write.taf(
  c("partab", "tab.summary", "natage", "fatage", "mohns_rho"),
  dir = "output"
)
```

This concludes the ouput script. To test the script you can run
`sourceTAF("output")`

``` r
sourceTAF("output")
```

    ## [12:49:00] output.R running...

    ## Loading objects:
    ##   fit

    ## Warning in FUN(X[[i]], ...): duplicated column name: Low

    ## [12:49:00]   output.R done

your project should now look like this:

``` r
                           
 example-4                 
  ¦--bootstrap             
  ¦   ¦--data              
  ¦   ¦   ¦--sam_config    
  ¦   ¦   ¦   °--model.cfg 
  ¦   ¦   °--sam_data      
  ¦   ¦       ¦--cn.dat    
  ¦   ¦       ¦--cw.dat    
  ¦   ¦       ¦--dw.dat    
  ¦   ¦       ¦--lf.dat    
  ¦   ¦       ¦--lw.dat    
  ¦   ¦       ¦--mo.dat    
  ¦   ¦       ¦--nm.dat    
  ¦   ¦       ¦--pf.dat    
  ¦   ¦       ¦--pm.dat    
  ¦   ¦       ¦--survey.dat
  ¦   ¦       °--sw.dat    
  ¦   ¦--DATA.bib          
  ¦   ¦--initial           
  ¦   ¦   °--data          
  ¦   ¦--sam_config.R      
  ¦   °--sam_data.R        
  ¦--data                  
  ¦   ¦--catage.csv        
  ¦   ¦--data.RData        
  ¦   ¦--datage.csv        
  ¦   ¦--landfrac.csv      
  ¦   ¦--latage.csv        
  ¦   ¦--maturity.csv      
  ¦   ¦--natmort.csv       
  ¦   ¦--propf.csv         
  ¦   ¦--propm.csv         
  ¦   ¦--wcatch.csv        
  ¦   ¦--wdiscards.csv     
  ¦   ¦--wlandings.csv     
  ¦   °--wstock.csv        
  ¦--data.R                
  ¦--model                 
  ¦   ¦--fit.RData         
  ¦   °--retro_fit.RData   
  ¦--model.R               
  ¦--output                
  ¦   ¦--fatage.csv        
  ¦   ¦--mohns_rho.csv     
  ¦   ¦--natage.csv        
  ¦   ¦--partab.csv        
  ¦   °--tab_summary.csv   
  ¦--output.R              
  °--report.R              
```

## Formatted output for reporting

It is often of use to split up the reporting into several scripts. This
can be done in any section, but is most common in the report section. Do
do this, you create scripts called `report_*.R` and your `report.R`
script becomes a like a recipe, that sources each relavent script in
turn. In this example we are going to make three seperate scripts, and
an R markdown script to create a report:

  - report\_plots.R
  - report\_tables.R

This means that the central `report.R` script will look like this:

``` r
## Prepare plots and tables for report

## Before:
## After:

library(icesTAF)

mkdir("report")

sourceTAF("report_plots.R")
sourceTAF("report_tables.R")
sourceTAF("report_doc.R")
```

The contents of these scripts are very much incomplete and are here just
to serve as an example. A simple example of the `report_plots.R` script
is:

``` r
library(icesTAF)
library(stockassessment)

mkdir("report")

load("model/fit.rData")
load("model/retro_fit.rData")

## input data plots

## ....

## model output plots ##
taf.png("summary", width = 1600, height = 2000)
plot(fit)
dev.off()

taf.png("SSB")
ssbplot(fit, addCI = TRUE)
dev.off()

taf.png("Fbar")
fbarplot(fit, xlab = "", partial = FALSE)
dev.off()

taf.png("Rec")
recplot(fit, xlab = "")
dev.off()

taf.png("Landings")
catchplot(fit, xlab = "")
dev.off()

taf.png("retrospective", width = 1600, height = 2000)
plot(retro_fit)
dev.off()
```

and this can be run and tested using `sourceTAF("report_plots")`, or
simply `source("report_plots.R")`

A simple `report_tables.R` script is

``` r
mkdir("report")

load("model/fit.RData", verbose = TRUE)

years <- unique(fit$data$aux[, "year"])

## catage
catage <- read.taf("data/catage.csv")
# row.names(catage) <- years[1:nrow(catage)]

catage <- cbind(catage, total = rowSums(catage))
catage <- rbind(catage, mean = colMeans(catage))

write.taf(catage, "report/catage.csv")
```

## Writting an RMarkdown report

In completing this section we will create three more scripts:

  - report\_doc.R
  - report.Rmd
  - utilities.R

And add an extra record to the `DATA.bib` file, which will get a
template word document that will be used in the `report.Rmd` to produce
a work document with preset formatting.

And the `report_doc.R` script will generally look like this

``` r
library(rmarkdown)

source("utilities.R")

mkdir("report")

# combine into a word and html document
render("report.Rmd",
  output_format = c("word_document", "html_document"),
  encoding = "UTF-8"
)

# move to report folder
cp("report.html", "report", move = TRUE)
cp("report.docx", "report", move = TRUE)
```

The utilities script is a place you can keep useful functions. In this
exmaple it is a function to help make nice tables, and contains just one
function

``` r
# utilities.R
style_table1 <- function(tab) {
  # Capitalize first letter of column, make header, last column and second
  # last row in boldface and make last row italic
  names(tab) <- pandoc.strong.return(names(tab))
  emphasize.strong.cols(ncol(tab))
  emphasize.strong.rows(nrow(tab))
  set.alignment("right")

  return(tab)
}
```

The `report.Rmd` script is very much an example and not a suggestion.
(more to come later).

The code is found here:
[report.Rmd](https://github.com/ices-taf-dev/wiki-example-stockassessment/blob/main/report.Rmd)

and this requires an additional file in the bootstrap data folder, a
word document that acts like a template for formats and styles. To add
this run:

``` r
draft.data(
  data.scripts = NULL,
  data.files = "reportTemplate.docx",
  originator = "ICES",
  year = 2019,
  title = "ICES TAF word template for report automation",
  source = "https://github.com/ices-taf/doc/raw/master/reportTemplate.docx",
  append = TRUE,
  file = TRUE
)
setwd("..")
```

and then run `taf.bootstrap()` again to fetch the word template into the
`bootstrap/data` folder

``` r
taf.bootstrap()
```

    ## [12:49:01] Boot procedure running...

    ## Processing DATA.bib

    ## [12:49:01] * sam_data

    ##   Skipping script 'sam_data.R' (directory contains files already).

    ## [12:49:01] * sam_config

    ##   Skipping script 'sam_config.R' (directory contains files already).

    ## [12:49:01] * reportTemplate.docx

    ## [12:49:01] Boot procedure done

your project should now look like this:

``` r
                                
 example-4                      
  ¦--bootstrap                  
  ¦   ¦--data                   
  ¦   ¦   ¦--reportTemplate.docx
  ¦   ¦   ¦--sam_config         
  ¦   ¦   ¦   °--model.cfg      
  ¦   ¦   °--sam_data           
  ¦   ¦       ¦--cn.dat         
  ¦   ¦       ¦--cw.dat         
  ¦   ¦       ¦--dw.dat         
  ¦   ¦       ¦--lf.dat         
  ¦   ¦       ¦--lw.dat         
  ¦   ¦       ¦--mo.dat         
  ¦   ¦       ¦--nm.dat         
  ¦   ¦       ¦--pf.dat         
  ¦   ¦       ¦--pm.dat         
  ¦   ¦       ¦--survey.dat     
  ¦   ¦       °--sw.dat         
  ¦   ¦--DATA.bib               
  ¦   ¦--initial                
  ¦   ¦   °--data               
  ¦   ¦--sam_config.R           
  ¦   °--sam_data.R             
  ¦--data                       
  ¦   ¦--catage.csv             
  ¦   ¦--data.RData             
  ¦   ¦--datage.csv             
  ¦   ¦--landfrac.csv           
  ¦   ¦--latage.csv             
  ¦   ¦--maturity.csv           
  ¦   ¦--natmort.csv            
  ¦   ¦--propf.csv              
  ¦   ¦--propm.csv              
  ¦   ¦--wcatch.csv             
  ¦   ¦--wdiscards.csv          
  ¦   ¦--wlandings.csv          
  ¦   °--wstock.csv             
  ¦--data.R                     
  ¦--model                      
  ¦   ¦--fit.RData              
  ¦   °--retro_fit.RData        
  ¦--model.R                    
  ¦--output                     
  ¦   ¦--fatage.csv             
  ¦   ¦--mohns_rho.csv          
  ¦   ¦--natage.csv             
  ¦   ¦--partab.csv             
  ¦   °--tab_summary.csv        
  ¦--output.R                   
  ¦--report.R                   
  ¦--report.Rmd                 
  ¦--report_doc.R               
  ¦--report_plots.R             
  ¦--report_tables.R            
  °--utilities.R                
```

Once all this code is in place the whole report section can be run
`sourceTAF("report")`

    ## [12:49:02] report.R running...

    ## [12:49:02] report_plots.R running...

    ## [12:49:03]   report_plots.R done

    ## [12:49:03] report_tables.R running...

    ## [12:49:03]   report_tables.R done

    ## [12:49:03] report_doc.R running...

    ## 
    ## 
    ## processing file: report.Rmd

    ##   |                                                                                   |                                                                           |   0%  |                                                                                   |....                                                                       |   6%
    ##   ordinary text without R code
    ## 
    ##   |                                                                                   |.........                                                                  |  12%
    ## label: libraries (with options) 
    ## List of 1
    ##  $ include: logi FALSE
    ## 
    ##   |                                                                                   |.............                                                              |  18%
    ##   ordinary text without R code
    ## 
    ##   |                                                                                   |..................                                                         |  24%
    ## label: chunk_setup (with options) 
    ## List of 1
    ##  $ include: logi FALSE
    ## 
    ##   |                                                                                   |......................                                                     |  29%
    ##   ordinary text without R code
    ## 
    ##   |                                                                                   |..........................                                                 |  35%
    ## label: pander_settings (with options) 
    ## List of 1
    ##  $ include: logi FALSE
    ## 
    ##   |                                                                                   |...............................                                            |  41%
    ##   ordinary text without R code
    ## 
    ##   |                                                                                   |...................................                                        |  47%
    ## label: caption_counters (with options) 
    ## List of 1
    ##  $ include: logi FALSE
    ## 
    ##   |                                                                                   |........................................                                   |  53%
    ##   ordinary text without R code
    ## 
    ##   |                                                                                   |............................................                               |  59%
    ## label: catch_table
    ##   |                                                                                   |.................................................                          |  65%
    ##   ordinary text without R code
    ## 
    ##   |                                                                                   |.....................................................                      |  71%
    ## label: mohns
    ##   |                                                                                   |.........................................................                  |  76%
    ##    inline R code fragments
    ## 
    ##   |                                                                                   |..............................................................             |  82%
    ## label: retro_plot (with options) 
    ## List of 1
    ##  $ fig.cap: symbol cap_in
    ## 
    ##   |                                                                                   |..................................................................         |  88%
    ##   ordinary text without R code
    ## 
    ##   |                                                                                   |.......................................................................    |  94%
    ## label: catch_plot (with options) 
    ## List of 1
    ##  $ fig.cap: symbol cap_in
    ## 
    ##   |                                                                                   |...........................................................................| 100%
    ##   ordinary text without R code

    ## output file: report.knit.md

    ## "C:/Users/colin/AppData/Local/CONTIN~1/MINICO~1/Library/bin/pandoc" +RTS -K512m -RTS report.knit.md --to docx --from markdown+autolink_bare_uris+tex_math_single_backslash --output report.docx --lua-filter "D:\R\win-library\4.2\rmarkdown\rmarkdown\lua\pagebreak.lua" --table-of-contents --toc-depth 3 --highlight-style tango --reference-doc "bootstrap\data\reportTemplate.docx" --filter "C:/Users/colin/AppData/Local/CONTIN~1/MINICO~1/Library/bin/pandoc-citeproc.exe"

    ## 
    ## Output created: report.docx
    ## 
    ## 
    ## processing file: report.Rmd

    ##   |                                                                                   |                                                                           |   0%  |                                                                                   |....                                                                       |   6%
    ##   ordinary text without R code
    ## 
    ##   |                                                                                   |.........                                                                  |  12%
    ## label: libraries (with options) 
    ## List of 1
    ##  $ include: logi FALSE
    ## 
    ##   |                                                                                   |.............                                                              |  18%
    ##   ordinary text without R code
    ## 
    ##   |                                                                                   |..................                                                         |  24%
    ## label: chunk_setup (with options) 
    ## List of 1
    ##  $ include: logi FALSE
    ## 
    ##   |                                                                                   |......................                                                     |  29%
    ##   ordinary text without R code
    ## 
    ##   |                                                                                   |..........................                                                 |  35%
    ## label: pander_settings (with options) 
    ## List of 1
    ##  $ include: logi FALSE
    ## 
    ##   |                                                                                   |...............................                                            |  41%
    ##   ordinary text without R code
    ## 
    ##   |                                                                                   |...................................                                        |  47%
    ## label: caption_counters (with options) 
    ## List of 1
    ##  $ include: logi FALSE
    ## 
    ##   |                                                                                   |........................................                                   |  53%
    ##   ordinary text without R code
    ## 
    ##   |                                                                                   |............................................                               |  59%
    ## label: catch_table
    ##   |                                                                                   |.................................................                          |  65%
    ##   ordinary text without R code
    ## 
    ##   |                                                                                   |.....................................................                      |  71%
    ## label: mohns
    ##   |                                                                                   |.........................................................                  |  76%
    ##    inline R code fragments
    ## 
    ##   |                                                                                   |..............................................................             |  82%
    ## label: retro_plot (with options) 
    ## List of 1
    ##  $ fig.cap: symbol cap_in
    ## 
    ##   |                                                                                   |..................................................................         |  88%
    ##   ordinary text without R code
    ## 
    ##   |                                                                                   |.......................................................................    |  94%
    ## label: catch_plot (with options) 
    ## List of 1
    ##  $ fig.cap: symbol cap_in
    ## 
    ##   |                                                                                   |...........................................................................| 100%
    ##   ordinary text without R code

    ## output file: report.knit.md

    ## "C:/Users/colin/AppData/Local/CONTIN~1/MINICO~1/Library/bin/pandoc" +RTS -K512m -RTS report.knit.md --to html4 --from markdown+autolink_bare_uris+tex_math_single_backslash --output report.html --lua-filter "D:\R\win-library\4.2\rmarkdown\rmarkdown\lua\pagebreak.lua" --lua-filter "D:\R\win-library\4.2\rmarkdown\rmarkdown\lua\latex-div.lua" --self-contained --variable bs3=TRUE --section-divs --template "D:\R\win-library\4.2\rmarkdown\rmd\h\default.html" --no-highlight --variable highlightjs=1 --variable theme=bootstrap --mathjax --variable "mathjax-url=https://mathjax.rstudio.com/latest/MathJax.js?config=TeX-AMS-MML_HTMLorMML" --include-in-header "C:\Users\colin\AppData\Local\Temp\RtmpcHh2fL\rmarkdown-str521c61d87104.html" --filter "C:/Users/colin/AppData/Local/CONTIN~1/MINICO~1/Library/bin/pandoc-citeproc.exe"

    ## 
    ## Output created: report.html

    ## [12:49:12]   report_doc.R done

    ## [12:49:12]   report.R done

``` r
setwd("..")
```

your completed project should now look like this:

``` r
                                
 example-4                      
  ¦--bootstrap                  
  ¦   ¦--data                   
  ¦   ¦   ¦--reportTemplate.docx
  ¦   ¦   ¦--sam_config         
  ¦   ¦   ¦   °--model.cfg      
  ¦   ¦   °--sam_data           
  ¦   ¦       ¦--cn.dat         
  ¦   ¦       ¦--cw.dat         
  ¦   ¦       ¦--dw.dat         
  ¦   ¦       ¦--lf.dat         
  ¦   ¦       ¦--lw.dat         
  ¦   ¦       ¦--mo.dat         
  ¦   ¦       ¦--nm.dat         
  ¦   ¦       ¦--pf.dat         
  ¦   ¦       ¦--pm.dat         
  ¦   ¦       ¦--survey.dat     
  ¦   ¦       °--sw.dat         
  ¦   ¦--DATA.bib               
  ¦   ¦--initial                
  ¦   ¦   °--data               
  ¦   ¦--sam_config.R           
  ¦   °--sam_data.R             
  ¦--data                       
  ¦   ¦--catage.csv             
  ¦   ¦--data.RData             
  ¦   ¦--datage.csv             
  ¦   ¦--landfrac.csv           
  ¦   ¦--latage.csv             
  ¦   ¦--maturity.csv           
  ¦   ¦--natmort.csv            
  ¦   ¦--propf.csv              
  ¦   ¦--propm.csv              
  ¦   ¦--wcatch.csv             
  ¦   ¦--wdiscards.csv          
  ¦   ¦--wlandings.csv          
  ¦   °--wstock.csv             
  ¦--data.R                     
  ¦--model                      
  ¦   ¦--fit.RData              
  ¦   °--retro_fit.RData        
  ¦--model.R                    
  ¦--output                     
  ¦   ¦--fatage.csv             
  ¦   ¦--mohns_rho.csv          
  ¦   ¦--natage.csv             
  ¦   ¦--partab.csv             
  ¦   °--tab_summary.csv        
  ¦--output.R                   
  ¦--report                     
  ¦   ¦--catage.csv             
  ¦   ¦--Fbar.png               
  ¦   ¦--Landings.png           
  ¦   ¦--Rec.png                
  ¦   ¦--report.docx            
  ¦   ¦--report.html            
  ¦   ¦--retrospective.png      
  ¦   ¦--SSB.png                
  ¦   °--summary.png            
  ¦--report.R                   
  ¦--report.Rmd                 
  ¦--report_doc.R               
  ¦--report_plots.R             
  ¦--report_tables.R            
  °--utilities.R                
```
