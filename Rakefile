require "rake"
require "fastercsv"
require "sequel"

namespace :db do
  
  desc "Rebuild geo database"
  task :rebuild do
    puts "Rebuilding geo database"
    File.delete('./db/geo.db') if File.exists?('./db/geo.db')
    db = Sequel.sqlite('./db/geo.db')

    # Cities
    db.create_table :cities do
      String :name
    end
    cities = db[:cities]
    FasterCSV.foreach("./db/cities.csv") do |row|
      cities.insert(:name => row[0])
    end

    # Counties
    db.create_table :counties do
      String :name
    end
    counties = db[:counties]
    FasterCSV.foreach("./db/counties.csv") do |row|
      counties.insert(:name => row[0])
    end
    
  end
  
end