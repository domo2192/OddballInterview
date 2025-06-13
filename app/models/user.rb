class User < ApplicationRecord
    has_many :moods
    has_many :stresses


    ## I would add validations and testing to all the models 
    ## I would also move some of these methods out to a service class as this is handling too much logic 
    ## bad day is still slow and could be improved further but it works now 
    
    # def bad_day(date)
    #    # A "bad day" is defined as a user's mood 
    #    # being in the 1-2 range or where their mood 
    #    # is a 3 and stress level is in the 4-5 range.
    #     mood = Mood.find_by(date: date, user_id: self.id)&.mood || 3 
    #     stress = Stress.find_by(date: date, user_id: self.id)&.stress || 1
    #     if mood && stress
    #         if (mood <= 2) || (mood== 3 && stress >= 4)
    #             return true
    #         end
    #     end
    #     return false
    # end

    # def bad_week(start_date)
    #     # All users who had two or more bad days in the 
    #     # week beginning 2017-05-07, displaying their username and 
    #     # the number of bad days that week. The list should be ordered descending by number of bad days
    #     edate = start_date + 6.days 
    #     bad_days = 0 
    #     (start_date..edate).each do |date|
    #         if bad_day(date)
    #             bad_days += 1
    #         end
    #     end
    #     return bad_days
    # end

    def bad_week(start_date)
        end_date = start_date + 6.days
        week_moods = moods.where(date: start_date..end_date).index_by(&:date)
        week_stresses = stresses.where(date: start_date..end_date).index_by(&:date)

        bad_days = 0
        (start_date..end_date).each do |date|
          # Use preloaded data instead of database queries
          mood = week_moods[date]&.mood || 3
          stress = week_stresses[date]&.stress || 1
          if bad_day_simple?(mood, stress)
            bad_days += 1
          end
        end
        
        bad_days
      end

    # def all_dates_for_user(user_id)
    #     # returns an array of all dates for a user using moods and stresses 
    #     moods_dates = moods.pluck(:date)
    #     stresses_dates = stresses.pluck(:date)
    #     all_dates = (moods_dates + stresses_dates).uniq.sort
    #     return all_dates
    # end 

    # def consecutive_bad_days_streaks
    #     # Show the 5 longest streaks of consecutive bad days across the entire dataset. It 
    #     # should display the username and their consecutive bad day stream, 
    #     # ordered descending by length of streak.
    #     streaks = []
    #     current_streak = 0 
    #     all_dates = all_dates_for_user(self.id)
    #     all_dates.each do |date|
    #         if bad_day(date)
    #             current_streak += 1 
    #         else
    #             if current_streak > 0 
    #                 streaks << current_streak 
    #                 current_streak = 0 
    #             end
    #         end
    #     end
    #     streaks << current_streak if current_streak > 0
    #     streaks.max
    # end
    def self.longest_consecutive_streaks(limit = 5)
        all_streaks = []
        
        # Only get users who have mood data
        User.joins(:moods).distinct.each do |user|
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
    
      def consecutive_bad_days_streaks
        # Preload all mood and stress data for this user in one go
        moods_hash = moods.index_by(&:date)
        stresses_hash = stresses.index_by(&:date)
        
        all_dates = moods_hash.keys.sort
        
        streaks = []
        current_streak = 0
        
        all_dates.each do |date|
          if bad_day_optimized(date, moods_hash, stresses_hash)
            current_streak += 1
          else
            if current_streak > 0
              streaks << current_streak
              current_streak = 0
            end
          end
        end
        
        streaks << current_streak if current_streak > 0
        streaks.max || 0
      end
    
      def bad_day_optimized(date, moods_hash, stresses_hash)
        mood = moods_hash[date]&.mood || 3
        stress = stresses_hash[date]&.stress || 1
        (mood <= 2) || (mood == 3 && stress >= 4)
      end

      def bad_day_simple?(mood, stress)
        (mood <= 2) || (mood == 3 && stress >= 4)
      end
end
