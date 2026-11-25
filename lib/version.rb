class Version
  MAYOR = 0
  MINOR = 0
  PATCH = 33

  def self.current
    "#{MAYOR}.#{MINOR}.#{PATCH}"
  end
end
