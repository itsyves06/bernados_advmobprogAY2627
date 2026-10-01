# Reinilyn Z. Bernados
## INF233
## CTADMOBL Advance Mobile Programming

A Flutter Project that focuses on Advance topics. Covering the web to mobile transactions.

## Lab Activity Instance

## Lab ACtivity 1 (Difference of Emphemeral and App)
- Empheral state is a local stuff that used by one one part of my app. While the App state is shared across many parts of my app.

## Lab Activity 2 ( Discuss how the model, services and screen interact with each other to render the API endpoint. Discuss about the new design pattern in this activity)

- I used a model to store the product data, a service to fetch it from the API, and screens to show it on the app so they work together, and this activity also showed a cleaner design pattern by separating data, logic, and UI into distinct files for easier maintenance. 

## Laboratory 3  (Discuss how the cart model, services and screen interact with each other to render the API endpoint going to the same detail_screen.dart. Discuss the updated design pattern in this activity. Also discuss how to use getbyId at Cart endpoint.)

- It is divided into three parts which are the Cart model that reads the data, and the Cart service fetch it from dummyjson, and the Cart screen shows it on the phone and lets you tap items to open the shared detail screen. This setup keeps the internet code separate from our screen design, which makes everything cleaner and lets us reuse the same detail page. The dummyjson gives us just one cart instead of a whole list and the service reads that single cart and prepares it so the screen can display it easily.

## Laboratory 4 (Discuss how the user model, services and screen interact with each other to render the API endpoint going to the profile_screen. Discuss the updated design pattern in this activity. Also discuss how to use the saved data in rendering the cart_screen by user id.)

- The app works by user data that retrieved by calling a service that will perform authentication, parsing and local caching in SharedPreferences. The ProfileScreen will then query the SharedPreferences to display the profile data. This follows a clean design pattern which keeps the code to handle data away from the code that deals with screens. The CartScreen can load the previously stored user ID from the local storage to load and show user-specific cart items.

## Laboratory 5 : Discuss how’s the workflow for the dummyJSON and Firebase implementation. From signIn to signUp. What is the main idea for the UserService implementation. What are the benefits of the Firebase implementation on the current laboratory(flutter application).

- The flutter app lets users sign up and sign in using dummyJSON for sample and Firebase for real account login. The UserService handles user tasks like creating accounts, logging in, and getting user details. Firebase makes the app safer, stores user data, and makes it easier to use the app with real users.

## Labortory 6

- This activity shows the process of a dummyjson account that can add to cart a product from product screen. This also shows chat process between multiple accounts. The messages are stored in Firestore Database and also the user details.