class Api::V1::DashboardController < ApplicationController

    def index
        # I would make this a param you could pass in so users could check bad weeks 
        @week_start = Date.parse('2017-05-07')
        dashboard_service = DashboardService.new
        
        @bad_days_users = dashboard_service.users_with_bad_days_in_week(@week_start)
        @longest_streaks = dashboard_service.longest_consecutive_streaks
    end
end 