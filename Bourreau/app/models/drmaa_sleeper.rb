
#
# CBRAIN Project
#
# DrmaaTask subclass
#
# Original author: Pierre Rioux
#
# $Id$
#

class DrmaaSleeper < DrmaaTask

  Revision_info="$Id$"

  def setup
    io = File.new("testsetup.txt","w")
    io.puts "Allo\n"
    io.close
    true
  end

  def drmaa_commands
    params  = self.params
    howlong = params[:howlong] || 2000
    [
      "pwd",
      "env",
      "cat testsetup.txt",
      "ls /does/not/exist",
      "sleep #{howlong}"
    ]
  end

  def save_results
    system("tar -cpf /tmp/sleeper#{self.object_id}.tar .")
    true
  end

end

