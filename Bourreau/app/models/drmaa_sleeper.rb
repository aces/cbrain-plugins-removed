
class DRMAA_Sleeper < DRMAATask

  def setup(params = {})
    io = File.new("testsetup.txt","w")
    io.puts "Allo\n"
    io.close
    true
  end

  def drmaa_commands(params = {})
    [
      "pwd",
      "env",
      "cat testsetup.txt",
      "ls /does/not/exist",
      "sleep 200"
    ]
  end

  def save_results(params = {})
    system("tar -cpf /tmp/saveres.tar .")
    true
  end

end

