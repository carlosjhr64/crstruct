Gem::Specification.new do |s|
  ## INFO ##
  s.name     = 'crstruct'
  s.version  = '2.0.261220'
  s.homepage = 'https://github.com/carlosjhr64/crstruct'
  s.author   = 'CarlosJHR64'
  s.email    = 'carlosjhr64@gmail.com'
  s.date     = '2026-12-20'
  s.licenses = ['MIT']
  ## DESCRIPTION ##
  s.summary  = <<~SUMMARY
    Ruby gem for an extremely lite OpenStruct like class with
    attributes that can only be set once, and then read thereafter.
  SUMMARY
  s.description = <<~DESCRIPTION
    Ruby gem for an extremely lite OpenStruct like class with
    attributes that can only be set once, and then read thereafter.

    The "CR" in `CRStruct` is for "Create and Read"...
    No "Update"...
    No "Delete".
  DESCRIPTION
  ## FILES ##
  s.require_paths = ['lib']
  s.files = %w[
    .version
    CREDITS.md
    README.md
    lib/crstruct.rb
  ]
  ## REQUIREMENTS ##
  s.required_ruby_version = '~> 4.0', '>= 4.0.0'
end
