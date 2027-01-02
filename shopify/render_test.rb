# Renders the recipe with Liquid, the template engine that Shopify publishes, and checks the page.
# Shopify adds its own `json` filter, which is stood in for here.
#
#   gem install liquid -v 5.14.1
#   ruby shopify/render_test.rb

require "json"
require "liquid"

module ShopifyJson
  def json(input) = JSON.generate(input)
end

SOURCE = File.read("#{__dir__}/agio-fit.liquid", encoding: "UTF-8")
RECIPE = Liquid::Template.parse(SOURCE, error_mode: :strict)
EXAMPLE = File.read("#{__dir__}/example-shirt.json", encoding: "UTF-8")

def render(cut, language = "en", recipe: RECIPE)
  field = cut ? { "agio_fit_cut_profile" => { "value" => cut } } : {}
  page = { "product" => { "handle" => "shirt", "metafields" => { "custom" => field } },
           "request" => { "locale" => { "iso_code" => language } } }
  recipe.render!(page, filters: [ShopifyJson], strict_filters: true)
end

def shirt
  JSON.parse(EXAMPLE).tap { |cut| yield cut if block_given? }
end

def rows(html) = html.scan('<th scope="row">').size

def handed(html) = JSON.parse(html[/#cut=([^"]+)"/, 1].tr("-_", "+/").unpack1("m").force_encoding("UTF-8"))

def downloaded(html) = JSON.parse(html[/base64,([^"]+)"/, 1].unpack1("m").force_encoding("UTF-8"))

def check(name, passed)
  puts "#{passed ? 'ok    ' : 'FAILED'}  #{name}"
  $failed ||= !passed
end

titles = { "en" => "Garment measurements", "it" => "Misure del capo", "fr" => "Mesures du vêtement",
           "de" => "Garment measurements", "fr-CA" => "Mesures du vêtement" }
titles.each { |language, title| check("the title in #{language}", render(shirt, language).include?("<summary>#{title}<")) }

html = render(shirt)
check("one row for each measurement in the file", rows(html) == shirt["sizes"][0]["finished_measurements"].size)
check("one column for each size", html.scan('<th scope="col">').size == shirt["sizes"].size + 1)
check("the downloaded file is the one the shop pasted", downloaded(html) == shirt)
check("decimals with a point in English", html.include?("<td>44.5</td>"))
check("decimals with a comma in Italian", render(shirt, "it").include?("<td>44,5</td>"))
check("no script and no image file", html !~ /<script|<img/)

pages = { "en" => "https://agiofit.org/try/", "it" => "https://agiofit.org/it/try/", "fr" => "https://agiofit.org/fr/try/" }
pages.each do |language, page|
  addresses = render(shirt, language).scan(/[^"]*https?:[^"#]*/)
  check("the only address of another site in #{language} is the button's", addresses == [page])
end
check("the button hands over the garment the shop pasted", handed(html) == shirt)
single = shirt { |cut| cut["sizes"] = cut["sizes"].first(1) }
{ "en" => "Will it fit me?", "it" => "Mi va bene?", "fr" => "Est-ce qu’il me va ?" }.each do |language, question|
  check("a garment in one size asks if it fits, in #{language}", render(single, language).include?("</svg>#{question}</a>"))
end
check("a garment in more sizes asks which one", html.include?("</svg>Find my size</a>"))
check("the button tells the other page nothing about this one",
      html.include?('target="_blank" rel="noopener noreferrer"'))

without = Liquid::Template.parse(SOURCE.sub("show_button = true", "show_button = false"), error_mode: :strict)
check("no button and no other address when it is turned off", render(shirt, recipe: without) !~ /https?:|#cut=/)

check("nothing when the field is missing", render(nil).strip.empty?)
check("nothing when the file has no sizes", render({ "sizes" => [] }).strip.empty?)

hostile = shirt { |cut| cut["sizes"][0]["size_label"] = "<img src=x onerror=alert(1)>" }
check("a size label is shown as text", render(hostile) !~ /<img/)

own = shirt { |cut| cut["sizes"][0]["finished_measurements"]["x_yoke"] = { "value" => 40, "unit" => "cm" } }
check("a name of the shop's own stays in the file, not in the table",
      rows(render(own)) == rows(html) && downloaded(render(own)) == own)

inches = shirt { |cut| cut["sizes"][0]["finished_measurements"]["chest_width"] = { "value" => 21.5, "unit" => "in" } }
check("the unit in each cell when a file mixes two", render(inches).include?("<td>21.5 in</td>"))
check("the unit above the table when there is one", html.include?("(cm)</p>"))

trousers = shirt { |cut| cut["category"] = "trousers" }
check("the waist of trousers is taken at the waistband", render(trousers).include?("at the top of the waistband"))
jacket = shirt { |cut| cut["category"] = "tailoring" }
check("the waist of a jacket is taken at the button", render(jacket).include?("level with the button worn closed") && !render(jacket).include?("at the narrowest point"))

round = shirt { |cut| cut["measurement_method"] = "circumference" }
check("widths taken all the way round say so", render(round).include?("taken all the way round"))

exit 1 if $failed
