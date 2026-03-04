# Uber-Surge-Pricing-Causal-Analysis

## Business context

Uber operates a smartphone marketplace that matches riders with “driver-partners” and processes payment in-app. A **product-session** begins when a rider opens the app and ends when the rider either **requests a ride or exits without purchasing**; Uber logs session-level actions and context **even when no purchase occurs**, enabling clean conversion measurement. 

The analysis focus is **UberX** (the core product in the study) and **surge pricing**, a dynamic price multiplier applied when rider demand exceeds available driver supply. Surge is shown to riders as a discretized multiplier (e.g., 1.2x, 1.3x), while the system also computes a continuous underlying value called the **“surge generator.”**  
Because prices are discretized, tiny changes in the surge generator can trigger a **discrete price jump** (e.g., around generator = **1.25**, price jumps from **1.2x to 1.3x**), creating a natural setup for causal estimation via regression discontinuity.  

## Decision question

**What is the causal impact of a surge price increase (e.g., 1.2x → 1.3x at the 1.25 surge-generator cutoff) on rider conversion (requesting a ride)?**
The business decision supported: calibrate surge step thresholds / pricing rules by quantifying how much demand drops at each discrete price jump (i.e., demand sensitivity / implied elasticity) using near-identical market conditions on either side of the cutoff.  

## Primary KPI

**Session purchase rate (conversion rate):** the **percent of UberX sessions that convert into a ride request** (“purchase” is treated as requesting a car).   
