# Lean - Modern Calorie Tracking Application
# Built with CoffeeScript and Backbone.js

class App
  constructor: ->
    @apiUrl = '/api/v1'
    @token = localStorage.getItem('auth_token')
    @currentUser = null
    @currentDate = new Date()
    @views = {}
    
    @initializeRouter()
    @initializeEventListeners()
    @checkAuthentication()

  # Initialize Backbone Router
  initializeRouter: ->
    AppRouter = Backbone.Router.extend
      routes:
        '': 'dashboard'
        'dashboard': 'dashboard'
        'goals': 'goals'
        'profile': 'profile'
        'login': 'login'

      dashboard: =>
        if @isAuthenticated()
          @showScreen('dashboard')
          @loadDashboardData()
        else
          @router.navigate('login', trigger: true)

      goals: =>
        if @isAuthenticated()
          @showScreen('goals')
          @loadGoals()
        else
          @router.navigate('login', trigger: true)

      profile: =>
        if @isAuthenticated()
          @showScreen('profile')
          @loadProfile()
        else
          @router.navigate('login', trigger: true)

      login: =>
        if @isAuthenticated()
          @router.navigate('dashboard', trigger: true)
        else
          @showScreen('auth')

    @router = new AppRouter()
    Backbone.history.start(pushState: false)

  # Initialize Event Listeners
  initializeEventListeners: ->
    # Theme toggle
    $('#theme-toggle').on 'click', @toggleTheme

    # Navigation
    $('.nav-item').on 'click', (e) =>
      e.preventDefault()
      route = $(e.currentTarget).attr('href').substring(1)
      $('.nav-item').removeClass('active')
      $(e.currentTarget).addClass('active')
      @router.navigate(route, trigger: true)

    # Auth tabs
    $('.tab-btn').on 'click', (e) =>
      tab = $(e.currentTarget).data('tab')
      $('.tab-btn').removeClass('active')
      $(e.currentTarget).addClass('active')
      $('.tab-content').removeClass('active')
      $("##{tab}-form").addClass('active')

    # Auth forms
    $('#login-form').on 'submit', @handleLogin
    $('#register-form').on 'submit', @handleRegister

    # Date navigation
    $('#prev-day').on 'click', => @navigateDate(-1)
    $('#next-day').on 'click', => @navigateDate(1)

    # Food logging
    $('.add-food').on 'click', @showFoodModal
    $('#food-form').on 'submit', @handleAddFood
    $('.modal-close, .modal-cancel').on 'click', @hideFoodModal

    # Goals form
    $('#goals-form').on 'submit', @handleUpdateGoals

    # Profile form  
    $('#profile-form').on 'submit', @handleUpdateProfile

    # Logout
    $('#logout').on 'click', @handleLogout

  # Authentication Methods
  checkAuthentication: ->
    if @token
      @makeApiCall 'GET', '/users/show', null, (data) =>
        @currentUser = data.user
        @showAuthenticatedUI()
        @router.navigate('dashboard', trigger: true)
      , =>
        @clearAuth()
        @router.navigate('login', trigger: true)
    else
      @router.navigate('login', trigger: true)

  isAuthenticated: ->
    !!@token and !!@currentUser

  setAuth: (token, user) ->
    @token = token
    @currentUser = user
    localStorage.setItem('auth_token', token)
    @showAuthenticatedUI()

  clearAuth: ->
    @token = null
    @currentUser = null
    localStorage.removeItem('auth_token')
    @showUnauthenticatedUI()

  showAuthenticatedUI: ->
    $('.app-header').removeClass('hidden')

  showUnauthenticatedUI: ->
    $('.app-header').addClass('hidden')

  # Authentication Handlers
  handleLogin: (e) =>
    e.preventDefault()
    email = $('#login-email').val()
    password = $('#login-password').val()

    @showLoading()
    @makeApiCall 'POST', '/login', { email, password }, (data) =>
      @hideLoading()
      @setAuth(data.token, data.user)
      @router.navigate('dashboard', trigger: true)
    , (error) =>
      @hideLoading()
      @showError('Invalid email or password')

  handleRegister: (e) =>
    e.preventDefault()
    name = $('#register-name').val()
    email = $('#register-email').val()
    password = $('#register-password').val()
    passwordConfirmation = $('#register-password-confirmation').val()

    if password != passwordConfirmation
      @showError('Passwords do not match')
      return

    userData =
      user:
        name: name
        email: email
        password: password
        password_confirmation: passwordConfirmation

    @showLoading()
    @makeApiCall 'POST', '/users', userData, (data) =>
      @hideLoading()
      @setAuth(data.token, data.user)
      @router.navigate('dashboard', trigger: true)
    , (error) =>
      @hideLoading()
      errors = error.responseJSON?.errors || ['Registration failed']
      @showError(errors.join(', '))

  handleLogout: =>
    @clearAuth()
    @router.navigate('login', trigger: true)

  # Dashboard Methods
  loadDashboardData: ->
    dateStr = @formatDate(@currentDate)
    @updateDateDisplay()
    
    @showLoading()
    @makeApiCall 'GET', "/food_logs?date=#{dateStr}", null, (data) =>
      @hideLoading()
      @displayFoodLogs(data.food_logs)
      @updateProgressDisplay(data.daily_totals, data.goals, data.progress)
    , =>
      @hideLoading()
      @showError('Failed to load dashboard data')

  displayFoodLogs: (foodLogs) ->
    # Clear all meal sections
    mealTypes = ['breakfast', 'lunch', 'dinner', 'preworkout', 'postworkout', 'snacks']
    for mealType in mealTypes
      $("##{mealType}-foods").empty()

    # Group and display food logs
    for foodLog in foodLogs
      @addFoodToMeal(foodLog)

  addFoodToMeal: (foodLog) ->
    mealContainer = $("##{foodLog.meal_type}-foods")
    foodItem = $("
      <div class='food-item animate-slide-up' data-id='#{foodLog.id}'>
        <div class='food-info'>
          <div class='food-name'>#{foodLog.food_name}</div>
          <div class='food-stats'>
            <span>#{foodLog.calories} cal</span>
            <span>#{foodLog.protein}g protein</span>
          </div>
        </div>
        <div class='food-actions'>
          <button class='btn-delete' onclick='app.deleteFoodLog(#{foodLog.id})'>
            <i class='fas fa-trash'></i>
          </button>
        </div>
      </div>
    ")
    mealContainer.append(foodItem)

  updateProgressDisplay: (dailyTotals, goals, progress) ->
    if not goals
      return

    # Update calories progress
    @updateProgressCircle('calories', dailyTotals.calories, goals.daily_calories, progress.calories)
    
    # Update protein progress  
    @updateProgressCircle('protein', dailyTotals.protein, goals.daily_protein, progress.protein)

  updateProgressCircle: (type, current, goal, progressData) ->
    percentage = Math.min((current / goal) * 100, 100)
    degrees = (percentage / 100) * 360

    progressCircle = $("##{type}-progress")
    progressCircle.css('--percentage', "#{degrees}deg")
    progressCircle.removeClass('danger warning success exceeded')
    progressCircle.addClass(progressData.status)

    $("##{type}-current").text(Math.round(current))
    $("##{type}-goal").text(goal)
    
    remaining = goal - current
    unit = if type == 'calories' then '' else 'g'
    
    if remaining > 0
      $("##{type}-remaining").text("#{Math.round(remaining)}#{unit} remaining")
    else
      exceeded = Math.abs(remaining)
      $("##{type}-remaining").text("#{Math.round(exceeded)}#{unit} over goal")

  # Food Modal Methods
  showFoodModal: (e) =>
    @currentMealType = $(e.currentTarget).data('meal')
    $('#food-modal').addClass('active')
    $('#food-name').focus()

  hideFoodModal: =>
    $('#food-modal').removeClass('active')
    $('#food-form')[0].reset()

  handleAddFood: (e) =>
    e.preventDefault()
    
    foodData =
      food_log:
        meal_type: @currentMealType
        food_name: $('#food-name').val()
        calories: parseInt($('#food-calories').val())
        protein: parseFloat($('#food-protein').val())
        logged_at: new Date().toISOString()

    @showLoading()
    @makeApiCall 'POST', '/food_logs', foodData, (data) =>
      @hideLoading()
      @hideFoodModal()
      @addFoodToMeal(data.food_log)
      @loadDashboardData() # Refresh to update progress
    , (error) =>
      @hideLoading()
      errors = error.responseJSON?.errors || ['Failed to add food']
      @showError(errors.join(', '))

  deleteFoodLog: (id) ->
    if confirm('Are you sure you want to delete this food item?')
      @makeApiCall 'DELETE', "/food_logs/#{id}", null, =>
        $(".food-item[data-id='#{id}']").fadeOut =>
          $(".food-item[data-id='#{id}']").remove()
          @loadDashboardData() # Refresh to update progress
      , =>
        @showError('Failed to delete food item')

  # Goals Methods
  loadGoals: ->
    @makeApiCall 'GET', '/goals', null, (data) =>
      if data.goals.length > 0
        goal = data.goals[data.goals.length - 1] # Get latest goal
        $('#daily-calories').val(goal.daily_calories)
        $('#daily-protein').val(goal.daily_protein)

  handleUpdateGoals: (e) =>
    e.preventDefault()
    
    goalData =
      goal:
        daily_calories: parseInt($('#daily-calories').val())
        daily_protein: parseInt($('#daily-protein').val())

    @showLoading()
    @makeApiCall 'POST', '/goals', goalData, (data) =>
      @hideLoading()
      @showSuccess('Goals updated successfully!')
    , (error) =>
      @hideLoading()
      errors = error.responseJSON?.errors || ['Failed to update goals']
      @showError(errors.join(', '))

  # Profile Methods
  loadProfile: ->
    if @currentUser
      $('#profile-name').val(@currentUser.name)
      $('#profile-email').val(@currentUser.email)

  handleUpdateProfile: (e) =>
    e.preventDefault()
    
    profileData =
      user:
        name: $('#profile-name').val()
        email: $('#profile-email').val()

    @showLoading()
    @makeApiCall 'PUT', '/users/show', profileData, (data) =>
      @hideLoading()
      @currentUser = data.user
      @showSuccess('Profile updated successfully!')
    , (error) =>
      @hideLoading()
      errors = error.responseJSON?.errors || ['Failed to update profile']
      @showError(errors.join(', '))

  # Date Navigation
  navigateDate: (direction) ->
    @currentDate.setDate(@currentDate.getDate() + direction)
    @updateDateDisplay()
    @loadDashboardData()

  updateDateDisplay: ->
    today = new Date()
    if @formatDate(@currentDate) == @formatDate(today)
      $('#current-date').text('Today')
    else
      $('#current-date').text(@formatDate(@currentDate))

  formatDate: (date) ->
    date.toISOString().split('T')[0]

  # Theme Toggle
  toggleTheme: =>
    $body = $('body')
    if $body.hasClass('theme-dark')
      $body.removeClass('theme-dark').addClass('theme-light')
      $('#theme-toggle i').removeClass('fa-sun').addClass('fa-moon')
      localStorage.setItem('theme', 'light')
    else
      $body.removeClass('theme-light').addClass('theme-dark')
      $('#theme-toggle i').removeClass('fa-moon').addClass('fa-sun')
      localStorage.setItem('theme', 'dark')

  # Screen Management
  showScreen: (screenName) ->
    $('.screen').removeClass('active')
    $("##{screenName}-screen").addClass('active')

  # API Methods
  makeApiCall: (method, endpoint, data, successCallback, errorCallback) ->
    options =
      url: @apiUrl + endpoint
      method: method
      contentType: 'application/json'
      success: successCallback
      error: errorCallback || @handleApiError

    if @token
      options.beforeSend = (xhr) =>
        xhr.setRequestHeader('Authorization', "Bearer #{@token}")

    if data
      options.data = JSON.stringify(data)

    $.ajax(options)

  handleApiError: (xhr, status, error) =>
    if xhr.status == 401
      @clearAuth()
      @router.navigate('login', trigger: true)
    else
      console.error('API Error:', error)

  # UI Helper Methods
  showLoading: ->
    $('#loading').removeClass('hidden')

  hideLoading: ->
    $('#loading').addClass('hidden')

  showError: (message) ->
    # Simple alert for now - could be enhanced with toast notifications
    alert("Error: #{message}")

  showSuccess: (message) ->
    # Simple alert for now - could be enhanced with toast notifications  
    alert("Success: #{message}")

# Initialize the application
$ ->
  # Set theme from localStorage
  savedTheme = localStorage.getItem('theme') || 'dark'
  $('body').removeClass('theme-light theme-dark').addClass("theme-#{savedTheme}")
  
  if savedTheme == 'dark'
    $('#theme-toggle i').removeClass('fa-moon').addClass('fa-sun')
  else
    $('#theme-toggle i').removeClass('fa-sun').addClass('fa-moon')

  # Initialize app
  window.app = new App()