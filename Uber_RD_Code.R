
#################################################################################
############################ Class 10 Uber RD Code ##############################
#################################################################################

################################################################################
# If you have not set a default working directory for class, or you have not saved the data 
# for this exercise in the default working directory for class, you need to set the working
# directory to the folder in your computer that contains the file that contains the data 
# Before running line 11, paste the directory path between the quotation marks and remove the "#" symbol
# setwd("")
################################################################################

################################################################################
# If you have not installed these packages, remove the "#" symbol and run Lines 16-20 before proceeding.
#install.packages("stargazer")
#install.packages("rddensity")
#install.packages("rdd")
#install.packages("ggplot2")
library(stargazer)
library(rddensity)
library(rdd)
library(ggplot2)
################################################################################

# Bring in Uber data 
uber <- read.csv('Uber Inquiry Level Data 1-2x to 1-3x.csv')

# Look at the data
View(uber)

# Plot classic RD figure to assess whether there is a discontinuity
rdplot(y = uber$Purchased, x = uber$Surge.Generator, c = 1.25, p=1, nbins=20, binselect = "es", 
         title = "RD Plot - Uber Data",  
         y.label = "% Purchasing the Ride",  
         x.label = "Surge Generator at Time of Request" )

# Use histogram to examine likelihood of manipulation
  ggplot(uber, aes(x=Surge.Generator)) +
    geom_histogram(breaks=seq(1.200, 1.300, by=0.0025), color="blue", fill="white") +
    xlab("Surge Generator") + ylab("# of Ride Requests") + 
    ggtitle("Histogram to Look for Manipulation") +
      geom_vline(aes(xintercept=1.25),
                 linetype="dashed", size=1)
  
# We can also run a formal test for manipulation with rdd package  
  # McCrary (2008) sorting test is a common approach.
  # This function reports a p-value on the sorting test.
  # A small p-value provides evidence of sorting.
  # In the function, bw stands for "bandwidth", or how far away from the cutoff
  # observations can be included in the test sample. 
  DCdensity(uber$Surge.Generator, cutpoint=1.25, bw = 0.05)

# We can also test for a discontinuity in other request characteristics
#   For example, wait time
  rdplot(y = uber$ExpectedWaitTime, x = uber$Surge.Generator, c = 1.25, p=1, nbins=20, binselect = "es", 
          title = "Testing Smoothness in Expected Wait Time",  
          y.label = "Avg. Minutes",  
          x.label = "Surge Generator at Time of Request" )
  
# Now we feel confident to run regressions and interpret the estimate as a causal effect
 # Linear control for the running variable centered at the cutoff
 uber$Surge_high <- uber$Posted.Surge==1.3
 uber$Running <-scale(uber$Surge.Generator, center =1.25, scale = FALSE)
  
 # Linear RD
 rd_linear <- lm(Purchased~Surge_high+Running, data=uber)
 stargazer(rd_linear, title="Estimated Price Effect for 1.2 v 1.3", type = "text", align=TRUE, digits=4, report=('vc*sp'))
 
# Run the RD regression 3  ways to assess robustness of fit
 uber$Running_sq <- uber$Running^2
 
 rd_linear_pw <- lm(Purchased~Surge_high*Running, data=uber)
 rd_linear_quad <- lm(Purchased~Surge_high + Running + Running_sq, data=uber)
 rd_linear_pw_quad <- lm(Purchased~Surge_high*Running + Surge_high*Running_sq, data=uber)
 
 stargazer(rd_linear, rd_linear_pw, rd_linear_quad, rd_linear_pw_quad, 
           title = "Sensitivity to Regression Fit", type = "text",  report=('vc*sp'), dep.var.labels = c("Purchased"), column.labels=c("Linear", "Piecewise Linear", "Quadratic", "Piecewise Quadratic"), digits =3 )

# Run the RD regression narrowing the window but staying linear
 rd_linear_narrow <- lm(Purchased~Surge_high+Running, data=uber[(uber$Running>=-0.025&uber$Running<=0.025),])
 rd_linear_narrow_2 <- lm(Purchased~Surge_high+Running, data=uber[(uber$Running>=-0.01&uber$Running<=0.01),])
 
stargazer(rd_linear, rd_linear_narrow, rd_linear_narrow_2, 
          title = "Sensitivity to Narrowing Window", type = "text",  report=('vc*sp'), dep.var.labels = c(""), column.labels=c("All Data (1.2 to 1.3)", "Within .025 of Cutoff", "Within .01 of Cutoff"), column.separate = c(1,1,1), digits =3 )

# Check robustness to applying Imbens-Kalyanaraman (IK) optimal bandwidth selection algorithm

# Run regression with all data, linear on either side 
rd_all_data <-lm(Purchased ~ Surge_high + Running + Surge_high:Running, data = uber) 
# Select the IK bandwidth
ikbw <- IKbandwidth(uber$Running, uber$Purchased, cutpoint = 0)
# Run the same regression but limiting to ride requests in the IK bandwidth
rd_ik_band <- lm(Purchased ~ Surge_high + Running + Surge_high:Running, data = uber, subset = abs(Running) <= ikbw)
# Display a concise summary or export to stargazer:
stargazer(rd_all_data, rd_ik_band, title="IK Bandwidth", type = "text", align=TRUE, report=('vc*p'))





