#' Cost/Spread optimization was evaluated by COST INDEX (CI):
#' CI = "ROOM BUILDING COST"/"Total Nr. of lecture attendants" (over full course period --> 14 weeks)
#' THE LOWER THE COST INDEX THE BETTER!
#' Note: If you choose to increase the number of attendants, also increase "SeatRows" to get a squared seat distribution
#' 

##################
# PARAMETERS

rm(list = ls())
#set.seed(42)
library(tidyverse)
SeatRows =  6 # number of seat rows in room
dist = 0.5 # distance in between students
attendants_init = 36 # number of students
t_exp = 1 #infection threshold distance (m)
beta = 0.3 # prob. that an uninfected agent becomes inf, given contact with 1 inf agent
exp_0 = 3 # how many infections at start
n_lectures = 14 # Lecture duration (number of weeks)



###################
# ALLOCATION OF STUDENTS. PLACEMENT ON A GRID

Students = function(attendants, rows, distance, exposed) { #exposed = Nr. of initially exposed, randomly placed
  SeatRows = attendants / rows
  
  Student = data.frame(
    StudentNr = 1:attendants,
    X = 1:attendants %% SeatRows,
    # Putting seats into a coordinate system (x = seatnumber within a row)
    Y = floor(1:attendants / SeatRows - 0.0001) + 1,
    # -0.1 was added so that the tenth seat in each row is added to the proper row
    State = rep("S"),
    # all susceptible for now
    X_ex = rep(0:(SeatRows - 1) * distance, rows),
    # exact X and Y coordinates
    Y_ex = floor(0:(attendants - 1) / SeatRows) * distance,
    range = rep(0),
    stringsAsFactors = FALSE
  )
  
  Student$X[Student$X == 0] = SeatRows # Corrects the residual 0 of the modulo calculation
  ## Random picking of Exposed start population ##
  exp_stud = sample(1:attendants, exposed, replace = FALSE) # Selection of Exosed Students
  Student[exp_stud, ]$State = "E"
  
  return(Student)
}
# examples of initial arrangements
Students1 = Students(attendants_init, SeatRows, dist, exp_0)
Students225 = Students(225, 15, dist, exp_0)


################################################3
# INFECTION PROCESS
lecture = function(Student, # input Student dataframe
                   nTime, # course duration
                   Animation = FALSE, # activates visualization
                   Graph = FALSE, # show graph
                   BIG = FALSE, # for nr. of attendants bigger than 100
                   circular = FALSE) 
  { 
  Agents1 = Student
  dists = as.matrix(dist(cbind(Agents1$X_ex, Agents1$Y_ex)))
  
  
  # Overview table: Number of Students per state each week
  Output = data.frame(
    Week = 1:14,
    S = rep(0, nTime),
    E = rep(0, nTime),
    I = rep(0, nTime),
    R = rep(0, nTime))
  
  Output$S[1] = length(Agents1$State[Agents1$State == "S"])
  Output$E[1] = length(Agents1$State[Agents1$State == "E"])
  Output$I[1] = length(Agents1$State[Agents1$State == "I"])
  Output$R[1] = length(Agents1$State[Agents1$State == "R"])
  
  # repeat for every lecture
  for (t in 2:nTime) {
    
    
    
    Agents2 = Agents1 # copy of original for following generation
    
    # STOCHASTIC INFECTION OF Agents BASED ON NUMBER OF EXPOSED ONES AROUND THEM
    for (i in 1:length(Agents1$StudentNr)) {
      in_range = which(dists[i, ] <= t_exp)  # For every student scan its environment
      names(in_range) = NULL # deleting distracting labels
      # delete the student themselves from the in_range list (influences infection probability)
      selves = which(in_range == i)
      in_range = in_range[-selves]
      
      if (circular == TRUE){
      if(Agents1[i, ]$State == "R" ){
        beeta = beta/3 # half the rate of exposure for Recovered agents
        n_exp = sum(Agents1[in_range, ]$State == "E") # number of exposures
        
        p_exp = (1 - (1 - beeta) ^ n_exp) # probability to get exposed
        Agents1$range[i] = n_exp
        
        
        # Turn student into a zombie (exposed) if cointoss equals 1 (adapted probability p_exp)
        if (rbinom(1, 1, p_exp) == 1) {
          Agents2[i, ]$State = "E"
        }
      }
        if (Agents1[i, ]$State == "S"){ 
          n_exp = sum(Agents1[in_range, ]$State == "E") # number of exposures
          
          p_exp = (1 - (1 - beta) ^ n_exp) # probability to get exposed
          Agents1$range[i] = n_exp
          
          
          # Turn student into a zombie (exposed) if cointoss equals 1 (adapted probability p_exp)
          if (rbinom(1, 1, p_exp) == 1) {
            Agents2[i, ]$State = "E"
          }
        }
      }
      else {
      if (Agents1[i, ]$State == "S"){ 
        n_exp = sum(Agents1[in_range, ]$State == "E") # number of exposures
        
        p_exp = (1 - (1 - beta) ^ n_exp) # probability to get exposed
        Agents1$range[i] = n_exp
        
        
        # Turn student into a zombie (exposed) if cointoss equals 1 (adapted probability p_exp)
        if (rbinom(1, 1, p_exp) == 1) {
          Agents2[i, ]$State = "E"
        }
      }
    }
      #Defining whent to change from E --> I
      StateE = (1:max(Student$StudentNr))[Agents2$State == "E" & 
                                Agents1$State == "E"] 
      Agents2$State[StateE]  = "I"
      
      #Defining when to change from I --> R
      StateI = (1:max(Student$StudentNr))[Agents2$State == "I" &
                                Agents1$State == "I"]
      Agents2$State[StateI]  = "R"
      
    }
    
    #classroom overview in text style, for debugging
    seating = matrix(Agents1[, 4],
                     nrow = max(Agents1$X),
                     ncol = max(Agents1$X),
                     byrow = TRUE)
    
    
    Output$S[t] = length(Agents2$State[Agents2$State == "S"])
    Output$E[t] = length(Agents2$State[Agents2$State == "E"])
    Output$I[t] = length(Agents2$State[Agents2$State == "I"])
    Output$R[t] = length(Agents2$State[Agents2$State == "R"])
    
    # for the case that visualization is activated, two different plots for small/big room sizes
    if (Animation == TRUE) {
      if (BIG == TRUE) {
        display(Agents1, BIG = TRUE)
      }
      else {
        display(Agents1, BIG = FALSE)
      }
    }
    
    
    #updating the Agent dataframe for next week
    Agents1 = Agents2
  }
  
  #optional graph for overview over the disease progression
  if (Graph == TRUE){
    graph(Output)
  }
 

  return(Output)
  
}

# some further prerequisites for executing the lecture function: display and graph function

## drawing the room with seats colored
display = function(Agents1, BIG = FALSE) {
  # DRAWING CANVAS with different sizes
  if (BIG == TRUE) {
    plot(0,100,xlim = c(0, 200),      ylim = rev(c(0, 250)),
         axes = F,ylab = "", xlab = "",main = "SCREEN/LECTURER               ",type = "l")
  }
  else{plot(0,100,    xlim = c(0, 100),    ylim = rev(c(0, 100)),
       axes = F,ylab = "",xlab = "",main = "SCREEN/LECTURER         ",
    type = "l"  )}
  
  # colour definitions based on State
  for (s in Agents1$StudentNr) {
    x = Agents1[s, ]$X
    y = Agents1[s, ]$Y
    
    if (Agents1[s, ]$State == "E") {
      coleur = "red"
    }
    else if (Agents1[s, ]$State == "I") {
      coleur = "black"
    }
    else if (Agents1[s, ]$State == "R") {
      coleur = "lightgrey"
    }
    else{
      coleur = "forestgreen"
    }
    # DRAW THE TABLES
    polygon(c(x * 10, (x * 10) + 10, (x * 10) + 10, x * 10), c(15 * y +
                                                                 5, 15 * y + 5, (15 * y) + 14, (15 * y) + 14), col = coleur)
    
  }
}



# optional line plot, distribution of states
graph = function(Output){
  
  Week = 1:14
  Output_elongate <- gather(Output, key = State, value = Abundance,c("S", "E", "I","R")) #puts everything into one column (ggplot needs that)
  Output_elongate$State <- factor(Output_elongate$State, levels=c("S", "E", "I","R")) #reorder,because everything is twisted up somehow
  cols <- c("forestgreen", "red", "black", "lightblue")
  print(ggplot(Output_elongate, aes(Week,Abundance)) +   
    geom_line(aes(color=State))+
    scale_color_manual(values = cols))
  
}

# prints overview of States over time in console. only works about every 5th time it seems.. (after putting it into a function)
lecture(Students1, n_lectures, Animation = FALSE, BIG = FALSE)

# Figurative "animation" of spread. Navigate through time by using the Left/Right arrows of the plot pane
lecture(Students225, n_lectures, Animation = TRUE, BIG = TRUE) # For this you need to read in the 'display' function below!

# you can also plot a graph to see state composition over time
lecture(Students1, n_lectures, Animation = FALSE, BIG = FALSE, Graph = TRUE)

# examples for circular (Recovered can also become sick again)
lecture(Students1, n_lectures, Animation = TRUE, BIG = FALSE, Graph = FALSE, circular = TRUE)

lecture(Students225, n_lectures, Animation = TRUE, BIG = TRUE, Graph = FALSE, circular = TRUE)



#######################################33
# Calculation of CI by using the average nr. of total attendants over multiple simulations 
Cost_Index = function(Students, stat_strength = 5, BIG = FALSE,circular = FALSE) { #stat_strength = statistical power due to averaging the number of total course attendants
  dumpola = vector() #collection vector for nr. of attendants per simulation
  if(BIG == TRUE){buffer = 4} # buffer is added to the size of the room (additional costs)
  else{buffer = 2}
  
  # calculate the number of attendants for the number of times defined by stat_strength
  for (i in 1:stat_strength) {
    Student_copy = Students
    if (circular == TRUE){
      tmp = lecture(Student_copy, n_lectures, Animation = FALSE, BIG = FALSE,circular=TRUE)
    } 
    else{ tmp = lecture(Student_copy, n_lectures, Animation = FALSE, BIG = FALSE)}
    #summing up over all S, E and R over all weeks
    Output_elongate <-
      gather(tmp, key = State, value = Abundance, c("S", "E", "R"))
    
    total_attendants = sum(Output_elongate$Abundance)
    dumpola[i] = total_attendants
    
    #cost calculation
    room_area = (max(Student_copy$X_ex) + buffer) * (max(Student_copy$Y_ex) + buffer)  # Room size is composed of the area occupied by tables plus adding some room for a passage way and the lecturer
    room_cost = room_area * 100 # Build Cost: 100Fr./m^2
    
    
    # Calculate CI using the mean of iterations
    CI = room_cost / mean(dumpola)
    return(CI)
  }
  
}

#examples
Cost_Index(Students1, BIG = FALSE)
Cost_Index(Students1, BIG = FALSE,circular=TRUE)

Cost_Index(Students225, BIG = TRUE)

############################################
# Repeating the calculation of CI for a range of distances in order to find the optimal distance
optimizer = function(attendants,circular=FALSE) {

  dumpling = vector() #collecting CI values
  
  # Create Student dataframes with different distances
  for (i in 4:30) { #starting with 0.4m distance, up to 3m
    McGyver = Students(
      rows = sqrt(participants),
      distance = i / 10,
      exposed = exp_0
    )
    
    #differentiation between small and big room sizes
    if (attendants >= 100){dumpling[i] = Cost_Index(McGyver,BIG = TRUE)}
    else{dumpling[i] = Cost_Index(McGyver,BIG = FALSE,circular = circular)}

  }
  return(dumpling)
  #return(which.min(dumpling) / 10) # returns the distance with the lowest CI
}


# rarely gives a result, again due to a bug in the lecture function
optimizer(attendants = 36)
optimizer(participants = 36,circular = TRUE)

optimizer(participants = 225)
optimizer(participants = 225,circular = TRUE)


#for all our settings the smallest distance is the most cost effective room
