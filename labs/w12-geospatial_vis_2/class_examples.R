library(tidygeocoder)
library(maps)
library(ggplot2)

geo(address = "Kevin St Lower, Dublin 8, Ireland", method = "osm")

#geo(country = olympicdata$Country, method = "osm")


install.packages(c("rnaturalearth", "sf"))

library(rnaturalearth)
library(sf)

world_map <- ne_countries(scale = "medium", returnclass = "sf")


mydata <- data.frame(
  Longitude = c(-6.26, -0.13, 2.35, -74.00, 151.21),
  Latitude  = c(53.35, 51.51, 48.86, 40.71, -33.87),
  sales     = c(120, 200, 150, 300, 180)
)


world_map <- map_data("world")

gg <- ggplot() +
  geom_polygon(
    data = world_map,
    aes(x = long, y = lat, group = group),
    fill = "lightgray",
    colour = "white"
  ) +
  coord_fixed(1.3)

gg + 
  geom_point(
    data = mydata,
    aes(x = Longitude, y = Latitude),
    colour = "red"
  )


library(geosphere)
#Create dataset 
data <- rbind( Buenos_aires=c(-58,-34), 
               Paris=c(2,49), Melbourne=c(145,-38), 
               Saint.Petersburg=c(30.32, 59.93), Abidjan=c(-4.03, 5.33), 
               Montreal=c(-73.57, 45.52), Nairobi=c(36.82, -1.29), 
               Salvador=c(-38.5, -12.97) ) %>%
  as.data.frame() 
colnames(data)=c("long","lat")
# Generate all pairs of coordinates 
all_pairs <- cbind(t(combn(data$long, 2)), t(combn(data$lat, 2))) %>% 
  as.data.frame() 
colnames(all_pairs) <- c("long1","long2","lat1","lat2") 

# background map 
par(mar=c(0,0,0,0)) 
map('world',col="#f2f2f2", fill=TRUE, bg="white", lwd=0.05,mar=rep(0,4),border=0, ylim=c(-80,80) ) 

# A function to plot connections
plot_my_connection=function( dep_lon, dep_lat, arr_lon, arr_lat, ...){
  
  inter <- gcIntermediate(c(dep_lon, dep_lat), c(arr_lon, arr_lat), n=50, addStartEnd=TRUE, breakAtDateLine=F)       
  
  inter=data.frame(inter)
  
  diff_of_lon=abs(dep_lon) + abs(arr_lon)
  if(diff_of_lon > 180){
    lines(subset(inter, lon>=0), ...)
    lines(subset(inter, lon<0), ...)
  }else{
    lines(inter, ...)
  }
}

# add every connections: 
for(i in 1:nrow(all_pairs)){ 
  plot_my_connection(all_pairs$long1[i], all_pairs$lat1[i], all_pairs$long2[i], all_pairs$lat2[i], col="skyblue", lwd=1) } 

# add points and names of cities 
points(x=data$long, y=data$lat, col="slateblue", cex=2, pch=20) 
text(rownames(data), x=data$long, y=data$lat, col="slateblue", cex=1, pos=4) 


####################
library(reshape2)

crimes<-data.frame(state=tolower(rownames(USArrests)),USArrests)
crimesm<-melt(crimes,id=1)
states_map<-map_data("state")
ggplot(crimes, aes(map_id=state))+geom_map(aes(fill=Murder),map=states_map)+
  expand_limits(x=states_map$long,y=states_map$lat)


ggplot(crimes, aes(map_id=state))+geom_map(aes(fill=Murder),map=states_map)+
  expand_limits(x=states_map$long,y=states_map$lat)+
scale_fill_viridis_c(direction = -1)

######
library(gganimate)
library(gapminder)

p<-ggplot(gapminder, aes(gdpPercap, lifeExp, size = pop, colour = country)) +
  geom_point(alpha = 0.7, show.legend = FALSE) +
  scale_colour_manual(values = country_colors) +
  scale_size(range = c(2, 12)) +
  scale_x_log10() +
  facet_wrap(~continent) +
  # Here comes the gganimate specific bits
  labs(title = 'Year: {frame_time}', x = 'GDP per capita', y = 'life expectancy') +
  transition_time(year) +
  ease_aes('linear')

#setwd("C:/Users/YourName/Documents/plots")
anim_save(
  "gapminder.gif",
  animation = p,
  renderer = gifski_renderer(),
  width = 800,
  height = 600,
  fps = 10
)

