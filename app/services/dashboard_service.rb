class DashboardService
    def users_with_bad_days_in_week(start_date)
      users_with_counts = []
  
      User.all.each do |user|
        bad_days_count = user.bad_week(start_date)
        if bad_days_count >= 2
          users_with_counts << {
            user: user,
            bad_days_count: bad_days_count
          }
        end
      end
      
      users_with_counts.sort_by { |item| -item[:bad_days_count] }
    end
  
    def longest_consecutive_streaks(limit = 5)
      all_streaks = []
      
      User.all.each do |user|
        longest_streak = user.consecutive_bad_days_streaks
        if longest_streak > 0
          all_streaks << {
            user: user,
            streak_length: longest_streak
          }
        end
      end
      
      all_streaks.sort_by { |item| -item[:streak_length] }.first(limit)
    end
  end