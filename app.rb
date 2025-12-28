require "rubygems"
require "sinatra"
require 'net/smtp'
require 'mailfactory'
require 'sequel'
require 'builder'

class String
  
  def to_seo_url
    downcase.gsub(/[ ]/, '-')
  end
  
end

DB = Sequel.sqlite("./db/geo.db")

get "/" do
  @page_title = "Texas Health Insurance - Affordable Health Insurance for Texas"
  erb :index
end

get "/faq" do
  @page_title = "FAQ about Texas Health Insurance"
  erb :faq
end

get "/about" do
  @page_title = "About Texas Health Insurance"
  erb :about
end

get "/contact" do  
  @page_title = "Contact Texas Health Insurance"
  $errorsummary = ""
  erb :contact
end

post "/contact" do
  if  params['name'] === "" ||  params['emailaddress'] === "" ||   params['message'] === ""
    $errorsummary = ""
    erb :contact
  else
  	  mail = MailFactory.new()
      mail.to = "stan@purecreate.net"
      mail.from = params['emailaddress']
      mail.subject = "texaschip.info: " + params['subject']
      mail.text = params['message']
      mail.html = params['message'].gsub(/<\/?[^>]*>/, "")
  	  
  	  Net::SMTP.start('mail.purecreate.net', 25, 'mail.purecreate.net', "noreply@purecreate.net", "wA5ubrAvad6h", :plain) { |smtp|
          mail.to = "stan@a1webconsulting.com"
          smtp.send_message(mail.to_s(), "noreply@a1webconsulting.com", "stan@a1webconsulting.com")
      }
        
      redirect "/contact/thankyou"
  end
end

get "/contact/thankyou" do
  @page_title = "Thank You for Contacting Texas Health Insurance"
  erb :thankyou
end

get "/privacy" do
  @page_title = "Privacy Policy for Texas Health Insurance"
  erb :privacy
end

get "/terms" do
  @page_title = "Terms and Conditions for Texas Health Insurance"
  erb :terms
end

get "/startinsurancequote" do
  redirect "https://www.hometownquotes.com/index.cfm?camp=texaschip&affID=1100&prod_id=11&action=texaschiphealth.stepInsert1"
  erb :startinsurancequote
end

get "/sitemap.xml" do
	@cities = DB[:cities].order(:name)
	@counties = DB[:counties].order(:name)
	content_type 'application/xml', :charset => 'utf-8'
	
	builder do |xml|
		xml.instruct! :xml, :version => '1.0'
		xml.urlset :xmlns => "http://www.google.com/schemas/sitemap/0.9", :"xmlns:xsi" => "http://www.w3.org/2001/XMLSchema-instance", :"xsi:schemaLocation" => "http://www.sitemaps.org/schemas/sitemap/0.9 http://www.sitemaps.org/schemas/sitemap/0.9/sitemap.xsd" do
	      
			xml.url do
				xml.loc "http://www.texaschip.info/"
				xml.lastmod "2009-07-03T08:00:00-06:00"
				xml.priority "1.0"
				xml.changefreq "daily"
			end
				
			xml.url do
				xml.loc "http://www.texaschip.info/about"
				xml.lastmod "2009-07-03T08:00:00-06:00"
				xml.priority "0.1"
				xml.changefreq "yearly"
			end
				
			xml.url do
				xml.loc "http://www.texaschip.info/contact"
				xml.lastmod "2009-07-03T08:00:00-06:00"
				xml.priority "0.1"
				xml.changefreq "monthly"
			end
				
			xml.url do
				xml.loc "http://www.texaschip.info/privacy"
				xml.lastmod "2009-07-03T08:00:00-06:00"
				xml.priority "0.1"
				xml.changefreq "yearly"
			end
				
			xml.url do
				xml.loc "http://www.texaschip.info/terms"
				xml.lastmod "2009-07-03T08:00:00-06:00"
				xml.priority "0.1"
				xml.changefreq "yearly"
			end
				
			xml.url do
				xml.loc "http://www.texaschip.info/sitemap"
				xml.lastmod "2009-07-03T08:00:00-06:00"
				xml.priority "0.2"
				xml.changefreq "daily"
			end
				
			@cities.each do |city|
				xml.url do
					xml.loc "http://www.texaschip.info/" + city[:name].to_seo_url + "-health-insurance"
					xml.lastmod "2009-07-03T08:00:00-06:00"
					xml.priority "0.9"
					xml.changefreq "monthly"
				end
			end
			
			@counties.each do |county|
				xml.url do
					xml.loc "http://www.texaschip.info/" + county[:name].to_seo_url + "-health-insurance"
					xml.lastmod "2009-07-03T08:00:00-06:00"
					xml.priority "0.9"
					xml.changefreq "monthly"
				end
			end
		end
	end
end

get "/sitemap" do
  @page_title = "Site Map for Texas Health Insurance"
  @cities = DB[:cities].order(:name)
  @counties = DB[:counties].order(:name)
  erb :sitemap
end

get "/city/:city" do
	#"www.texaschip.info/city/La+Coste"

	puts params[:city] 

	city_name =  params[:city].gsub("+", "-").gsub(" ", "-").downcase

	puts city_name 
  
	redirect "/#{city_name}-health-insurance", 301
end

get "/county/:county" do
	#"www.texaschip.info/city/La+Coste"
	county_name =  params[:county].gsub("+", "-").gsub(" ", "-").downcase

	puts county_name 
	
	redirect "/#{county_name}-county-health-insurance", 301
end

get "/:county-county-health-insurance" do
  county_name = params[:county].gsub("-", " ").capitalize
  county_name = county_name.split(/\s+/).each{ |word| word.capitalize! }.join(' ')  

  puts county_name 
  
  @page_title = "#{county_name} Health Insurance - Texas Health Insurance"
  @county = DB[:counties].where(:name => county_name).first
  
  pass unless @county
  
  erb :county
end

get "/:city-health-insurance" do
  city_name = params[:city].gsub("-", " ").capitalize
  city_name = city_name.split(/\s+/).each{ |word| word.capitalize! }.join(' ')  
  puts city_name
  @page_title = "#{city_name} Health Insurance - #{city_name} TX Health Insurance - Texas Health Insurance"
  @city = DB[:cities].where(:name => city_name).first

  pass unless @city
  
  erb :city
end

not_found do
  @page_title = "Page Not Found - Texas Health Insurance"
  erb :"404"
end

error do
  @page_title = "An Error Occurred - Texas Health Insurance"
  #'Sorry there was a nasty error - ' + env['sinatra.error'].name
  erb :error
end
