# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
require 'csv'

# Create users 

puts "lets find these files "
users_file = Rails.root.join('db', 'data', 'users.csv')
moods_file = Rails.root.join('db', 'data', 'moods.csv')
stress_file = Rails.root.join('db', 'data', 'stress.csv')
if File.exist?(users_file) && File.exist?(moods_file) && File.exist?(stress_file)
    puts "Importing Users..."
    CSV.foreach(users_file, headers: true) do |row|
        User.find_or_create_by!(id: row['user_id']) do |user|
            user.full_name = row['full_name']
            user.user_name = row['user_name']
        end
    end

    puts "Importing Moods..."
    CSV.foreach(moods_file, headers: true) do |row|
        user = User.find_by(id: row['user_id'])
        if user
            user.moods.create!(date: Date.parse(row['date']),
                user_id: row['user_id'], mood: row['mood'].to_i)
        end
    end

    puts "Importing Stress Levels..."
    CSV.foreach(stress_file, headers: true) do |row|
        user = User.find_by(id: row['user_id'])
        if user
            user.stresses.create!(date: row['date'], stress: row['stress'].to_i)
        end
    end

    puts "Data import completed successfully."
else
    puts "Required CSV files are missing."
end

